# Line-by-Line Explanation: `src/internal/db/db.go`

> **Source file:** `src/internal/db/db.go`

## Short Summary (TL;DR)
- **What it does:** Parses a PostgreSQL connection string (`DATABASE_URL`), tunes production connection-pool limits (`MaxConns`, `MinConns`, `MaxConnLifetime`, `MaxConnIdleTime`), opens a thread-safe `*pgxpool.Pool`, and verifies the database is reachable within 5 seconds before returning.
- **Why it is needed:** Opening a brand-new TCP + TLS + Postgres authentication handshake on every HTTP request takes tens of milliseconds and quickly exhausts Postgres `max_connections` under load. A bounded pool reuses connections safely across concurrent goroutines.
- **Real-world production rule:** Never use a single `*pgx.Conn` in an HTTP server (it is not safe for concurrent queries) and never use unbounded pools; always tune `MaxConns`, rotate stale connections with `MaxConnLifetime`, and verify connectivity with a bounded `Ping` timeout at startup.

---

## Complete Source Code

```go
package db

import (
	"context"
	"fmt"
	"time"

	"github.com/jackc/pgx/v5/pgxpool"
)

func NewPool(ctx context.Context, databaseURL string) (*pgxpool.Pool, error) {
	cfg, err := pgxpool.ParseConfig(databaseURL)
	if err != nil {
		return nil, fmt.Errorf("parse database config: %w", err)
	}

	cfg.MaxConns = 25
	cfg.MinConns = 5
	cfg.MaxConnLifetime = 30 * time.Minute
	cfg.MaxConnIdleTime = 5 * time.Minute

	pool, err := pgxpool.NewWithConfig(ctx, cfg)
	if err != nil {
		return nil, fmt.Errorf("create connection pool: %w", err)
	}

	pingCtx, cancel := context.WithTimeout(ctx, 5*time.Second)
	defer cancel()

	if err := pool.Ping(pingCtx); err != nil {
		pool.Close()
		return nil, fmt.Errorf("ping database: %w", err)
	}

	return pool, nil
}
```

---

## Line-by-Line Breakdown

### Line 1: `package db`
- **What it is:** The Go package declaration for all files inside `src/internal/db/`.
- **Why we use it like that:** Matching package name (`db`) to folder name (`internal/db`) keeps imports clean (`db.NewPool(...)`), and placing it under `internal/` stops external repositories from importing your private DB setup.
- **What it does:** Declares that `NewPool` belongs to `package db`, imported by `cmd/api/main.go` as `"github.com/shumon/go-nethttp/internal/db"`.
- **Easy way to understand it:** Like creating `src/db/index.ts` in Node.js (`import { newPool } from './db'`) or `db/database.py` in FastAPI (`from db.database import engine`).
- **Real-world production case example:** In a multi-service Go monorepo, each service owns its own `internal/db` package so services don't share hidden global DB state.

---

### Lines 3–9: `import ( ... )`
- **What it is:** The grouped import block listing Go standard library packages first, then a blank line, then the third-party `pgxpool` package.
- **Why we use it like that:** `gofmt` separates stdlib packages from external `go.mod` modules so reviewers immediately see standard vs. third-party dependencies.
- **What it does:** Imports 4 packages into `db.go`:
  - `context` — carries cancellation signals and deadlines (used for startup `Ping` timeout and canceling pool creation).
  - `fmt` — builds wrapped error messages via `fmt.Errorf("...: %w", err)`.
  - `time` — provides `time.Minute` and `time.Second` duration units for pool lifetimes and timeouts.
  - `github.com/jackc/pgx/v5/pgxpool` — high-performance PostgreSQL connection pool built on `pgx/v5`.
- **Easy way to understand it:** Like the top of a Node.js database module:
  ```js
  import { setTimeout } from 'node:timers'; // built-in (like context, fmt, time)
  import { Pool } from 'pg';                // npm package (like pgxpool)
  ```
- **Real-world production case example:** Enforced by `gofmt`/`golangci-lint` in CI pipelines across Go backend teams.

#### Line 4: `"context"`
- **What it is:** Standard library package for deadlines, cancellation signals, and request-scoped propagation.
- **Why we use it like that:** In senior Go code, every I/O function (DB, HTTP client, Redis) accepts `ctx context.Context` as its first parameter so callers can abort hung operations.
- **What it does:** Provides `context.Context` and `context.WithTimeout(...)` used to bound `pool.Ping`.
- **Easy way to understand it:** Like `AbortController` / `AbortSignal` in JavaScript (`fetch(url, { signal })`) or `asyncio.wait_for(..., timeout=5)` in Python.
- **Real-world production case example:** During Kubernetes pod startup or shutdown, passing a signal-aware `ctx` prevents the app from hanging forever if Postgres DNS or network stalls.

#### Line 5: `"fmt"`
- **What it is:** Standard library formatting package.
- **Why we use it like that:** Used here for `fmt.Errorf("...: %w", err)` to add context while preserving the original underlying error.
- **What it does:** Formats human-readable error strings and wraps original errors.
- **Easy way to understand it:** Like wrapping an error in JS with `cause`: ``new Error("ping database failed", { cause: err })``.
- **Real-world production case example:** Lets callers use `errors.Is(err, context.DeadlineExceeded)` to tell whether DB startup failed because of a timeout vs. wrong password.

#### Line 6: `"time"`
- **What it is:** Standard library time and duration package.
- **Why we use it like that:** `pgxpool.Config` fields expect typed `time.Duration` values instead of ambiguous raw integers.
- **What it does:** Provides `time.Minute` and `time.Second` constants.
- **Easy way to understand it:** Instead of guessing whether `idleTimeoutMillis: 300000` in Node `pg` is seconds or ms, Go writes `5 * time.Minute` explicitly.
- **Real-world production case example:** Guarantees zero unit-conversion bugs when tuning DB connection timeouts and lifetimes.

#### Line 8: `"github.com/jackc/pgx/v5/pgxpool"`
- **What it is:** The official connection-pool subpackage of `pgx/v5` (the fastest idiomatic PostgreSQL driver in Go).
- **Why we use it like that:** Unlike `database/sql` (generic interface) or `pgx.Conn` (single non-thread-safe connection), `pgxpool.Pool` is concurrency-safe across thousands of goroutines and supports native PostgreSQL types (`TIMESTAMPTZ`, arrays, `pgconn.PgError`).
- **What it does:** Provides `ParseConfig`, `NewWithConfig`, and `*pgxpool.Pool`.
- **Easy way to understand it:** Exact Go equivalent of `new Pool({ ... })` from `pg` in Node.js or `create_engine(..., pool_size=25)` in FastAPI/SQLAlchemy.
- **Real-world production case example:** High-throughput Go microservices use `pgxpool` directly (or pair it with `sqlc`) for minimal allocations and full Postgres feature access.

---

### Line 11: `func NewPool(ctx context.Context, databaseURL string) (*pgxpool.Pool, error) {`
- **What it is:** Exported constructor function creating and validating a PostgreSQL connection pool.
- **Why we use it like that:** Accepting `ctx` and `databaseURL` as parameters (dependency injection) avoids global state and lets tests pass a test DB URL and custom timeout context.
- **What it does:** Takes 2 inputs and returns 2 outputs:
  - `ctx context.Context` — parent context controlling startup cancellation/deadlines.
  - `databaseURL string` — Postgres DSN string (e.g., `postgres://postgres:postgres@127.0.0.1:5432/go_db?sslmode=disable`).
  - `*pgxpool.Pool` — pointer to the ready, concurrency-safe connection pool.
  - `error` — non-nil if parsing, creation, or initial `Ping` fails.
- **Easy way to understand it:** Like writing `async function createDbPool(databaseUrl: string): Promise<Pool>` in TypeScript/Node, except Go returns `(pool, err)` instead of throwing.
- **Real-world production case example:** `main.go` calls `pool, err := db.NewPool(ctx, cfg.DatabaseURL)`, injects `pool` into repositories/handlers, and runs `defer pool.Close()`.

---

### Line 12: `cfg, err := pgxpool.ParseConfig(databaseURL)`
- **What it is:** Parses the DSN string into a mutable `*pgxpool.Config` struct without opening any network connections yet.
- **Why we use it like that:** `pgxpool.New(ctx, databaseURL)` uses default pool limits; calling `ParseConfig` first lets you customize `MaxConns`, `MinConns`, and lifetimes cleanly in code before connecting.
- **What it does:** Validates URL syntax, extracts host/port/user/password/dbname/SSL params, and returns `(*pgxpool.Config, error)`.
- **Easy way to understand it:** Like parsing a Postgres URL into an options object before passing it to `new Pool(options)` in Node `pg` or `create_engine(url, **options)` in SQLAlchemy.
- **Real-world production case example:** Allows overriding TLS `ConnConfig.TLSConfig` or `BeforeAcquire` hooks in production without messy string concatenation on `DATABASE_URL`.

---

### Lines 13–15: `if err != nil { return nil, fmt.Errorf("parse database config: %w", err) }`
- **What it is:** Early-return error guard with Go's `%w` error wrapping.
- **Why we use it like that:** Fails immediately if `DATABASE_URL` is malformed, and `%w` preserves the original error chain so callers can inspect it with `errors.Is` / `errors.As`.
- **What it does:** Checks if `ParseConfig` failed; if so, stops `NewPool` and returns `nil` pool plus a contextualized error.
- **Easy way to understand it:** Like catching a bad URL and re-throwing with context in JS:
  ```js
  try { parseConfig(url); } catch (err) { throw new Error("parse database config", { cause: err }); }
  ```
- **Real-world production case example:** Immediately catches typos in Helm/Terraform `DATABASE_URL` secrets (e.g., missing port or invalid query param) in deployment logs.

---

### Line 17: `cfg.MaxConns = 25`
- **What it is:** Sets the hard ceiling on simultaneous PostgreSQL connections this pool can open (`int32`).
- **Why we use it like that:** PostgreSQL performs poorly and runs out of memory/connection slots if hundreds of connections open at once (default Postgres `max_connections` is often `100`). Bounding each service instance protects the database.
- **What it does:** Caps the pool at 25 active + idle connections; extra concurrent requests wait briefly in queue until a connection is released or `ctx` expires.
- **Easy way to understand it:** Exact equivalent of `max: 25` in Node `pg.Pool` or `pool_size` + `max_overflow` in SQLAlchemy.
- **Real-world production case example:** If you run 4 replicas of your Go API behind a load balancer against a Postgres instance with `max_connections = 120`, setting `MaxConns = 25` per pod (`4 × 25 = 100`) leaves 20 slots safely for migrations/admin/monitoring.

---

### Line 18: `cfg.MinConns = 5`
- **What it is:** Sets the minimum number of connections the pool tries to keep warm (`int32`).
- **Why we use it like that:** Opening a fresh Postgres connection (TCP + TLS + auth) adds latency to the first requests after a quiet period. Keeping 5 warm connections avoids cold-start spikes.
- **What it does:** Instructs `pgxpool`'s background maintainer to keep at least 5 connections open when idle.
- **Easy way to understand it:** Like `min: 5` in Node `pg.Pool` or keeping `pool_size=5` warm workers ready in SQLAlchemy instead of `0`.
- **Real-world production case example:** Keeps tail latency (`p99`) low during morning traffic spikes on e-commerce or fintech APIs.

---

### Line 19: `cfg.MaxConnLifetime = 30 * time.Minute`
- **What it is:** Sets the maximum age of any connection from the moment it was created.
- **Why we use it like that:** Long-lived connections can get stuck on an old primary DB node after a failover, miss rotated DNS/IPs (RDS/PgBouncer), or accumulate server-side session memory in Postgres backends.
- **What it does:** Automatically closes and replaces any pooled connection once it reaches 30 minutes of age.
- **Easy way to understand it:** Exact equivalent of `pool_recycle=1800` (30 minutes) in Python SQLAlchemy.
- **Real-world production case example:** During AWS RDS Aurora failover or blue/green upgrades, `MaxConnLifetime` ensures stale connections cycle onto the new writer automatically.

---

### Line 20: `cfg.MaxConnIdleTime = 5 * time.Minute`
- **What it is:** Sets how long an unused connection above `MinConns` can sit idle before being closed.
- **Why we use it like that:** After a traffic burst (when the pool scaled up to 25 connections), keeping all 25 open during quiet hours wastes Postgres RAM (`~5–10 MB` per Postgres backend process).
- **What it does:** Closes surplus idle connections that haven't been used for 5 minutes, shrinking the pool back down toward `MinConns`.
- **Easy way to understand it:** Same as `idleTimeoutMillis: 300000` in Node `pg.Pool`—scales connections up for rush hour, then closes extras when traffic drops.
- **Real-world production case example:** Reduces memory pressure on shared staging/production Postgres clusters during off-peak hours.

---

### Line 22: `pool, err := pgxpool.NewWithConfig(ctx, cfg)`
- **What it is:** Instantiates the `*pgxpool.Pool` using the tuned `cfg`.
- **Why we use it like that:** `NewWithConfig` initializes the pool and its background health-check goroutine—importantly, in `pgx/v5`, `NewWithConfig` does **not** guarantee the DB is actually reachable yet (connections may be established lazily/asynchronously!).
- **What it does:** Allocates the pool manager, starts internal connection maintenance, and returns `(*pgxpool.Pool, error)`.
- **Easy way to understand it:** Similar to `const pool = new Pool(cfg)` in Node `pg` or `create_engine(...)` in SQLAlchemy—creating the pool object doesn't automatically prove Postgres is online yet!
- **Real-world production case example:** Because `NewWithConfig` can succeed even while Postgres is still booting, senior Go engineers **always** follow it with an explicit `Ping`.

---

### Lines 23–25: `if err != nil { return nil, fmt.Errorf("create connection pool: %w", err) }`
- **What it is:** Early error check for pool creation failure.
- **Why we use it like that:** Separates pool-initialization errors from `ParseConfig` and `Ping` errors in logs via distinct wrapped prefixes.
- **What it does:** Returns `nil` and a wrapped error if `NewWithConfig` fails.
- **Easy way to understand it:** Like checking `if (!pool) throw new Error(...)` right after pool initialization.
- **Real-world production case example:** Makes root-cause triage instant in logs (`parse database config` vs `create connection pool` vs `ping database`).

---

### Line 27: `pingCtx, cancel := context.WithTimeout(ctx, 5*time.Second)`
- **What it is:** Creates a derived child context that automatically cancels after 5 seconds (or earlier if parent `ctx` cancels).
- **Why we use it like that:** Without a timeout, `pool.Ping(ctx)` against a firewalled or frozen Postgres IP could hang for minutes waiting on OS TCP timeouts.
- **What it does:** Returns `pingCtx` (the bounded context) and `cancel` (a cleanup function releasing the internal timer).
- **Easy way to understand it:** Like creating a 5-second `AbortSignal.timeout(5000)` in JS before awaiting a startup DB check:
  ```js
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), 5000);
  ```
- **Real-world production case example:** Ensures containers fail fast within 5 seconds on misconfigured VPC security groups or dead DB hosts so orchestrators restart or alert promptly.

---

### Line 28: `defer cancel()`
- **What it is:** Schedules `cancel()` to run automatically as soon as `NewPool` returns (whether it succeeds or fails).
- **Why we use it like that:** `context.WithTimeout` allocates an internal timer goroutine/resource until the timeout expires or `cancel()` is called. Calling `defer cancel()` frees that timer immediately if `Ping` finishes in 2ms instead of waiting 5 seconds.
- **What it does:** Prevents a timer/context leak on every call to `NewPool` (and satisfies `go vet` / `lostcancel` checks!).
- **Easy way to understand it:** Identical to `try { ... } finally { clearTimeout(timer); }` in JavaScript or `try ... finally` cleanup in Python.
- **Real-world production case example:** Standard Go rule (`go vet` flags missing `cancel()` calls because forgetting it in request paths causes real memory leaks in production).

---

### Line 30: `if err := pool.Ping(pingCtx); err != nil {`
- **What it is:** Go scoped `if` calling `pool.Ping(pingCtx)` (which acquires a connection and verifies Postgres responds) and checking its error inline.
- **Why we use it like that:** Because `NewWithConfig` doesn't guarantee a live DB handshake, `Ping` proves host, port, credentials, TLS, and database name (`go_db`) actually work right now.
- **What it does:** Attempts a real round-trip connection/ping to PostgreSQL under the 5-second `pingCtx` deadline.
- **Easy way to understand it:** Like running `await pool.query('SELECT 1')` at Express/FastAPI startup to verify the DB is alive before listening on HTTP.
- **Real-world production case example:** Prevents a Kubernetes pod from passing startup and starting to accept user HTTP requests only to fail every single API call with `connection refused`.

---

### Line 31: `pool.Close()`
- **What it is:** Cleanly shuts down the pool and its background maintenance goroutines when `Ping` fails.
- **Why we use it like that:** `NewWithConfig` already succeeded on line 22 and started background pool goroutines; if `Ping` fails and you return without `pool.Close()`, those background goroutines leak.
- **What it does:** Closes any opened sockets and stops the `pgxpool` maintainer before returning the error.
- **Easy way to understand it:** Like calling `await pool.end()` in a Node `catch` block if `SELECT 1` fails during startup:
  ```js
  try { await pool.query('SELECT 1'); }
  catch (err) { await pool.end(); throw err; }
  ```
- **Real-world production case example:** Crucial in retry loops or integration tests where `NewPool` might be called multiple times—without `pool.Close()`, leaked goroutines show up in `pprof` and fail leak detectors (`goleak`).

---

### Line 32: `return nil, fmt.Errorf("ping database: %w", err)`
- **What it is:** Returns `nil` pool and a wrapped ping error if `Ping` failed.
- **Why we use it like that:** Gives callers (`main.go`) both a clear `"ping database: ..."` prefix and the wrapped root cause (`connection refused`, `password authentication failed`, or `context deadline exceeded`).
- **What it does:** Exits `NewPool` early with failure.
- **Easy way to understand it:** Like `throw new Error("ping database failed", { cause: err })` in JS after cleaning up the pool.
- **Real-world production case example:** Lets startup logs immediately distinguish between bad credentials vs. unreachable Postgres container.

---

### Line 35: `return pool, nil`
- **What it is:** Happy-path return at the bottom of `NewPool`.
- **Why we use it like that:** Follows Go's early-return pattern—all errors are handled above so the success path sits flat at the end.
- **What it does:** Hands the live, tuned, verified `*pgxpool.Pool` and `nil` error back to `main.go`.
- **Easy way to understand it:** Like `return pool;` at the end of an async JS `createPool()` helper once `SELECT 1` succeeds.
- **Real-world production case example:** `main.go` receives `pool`, registers `defer pool.Close()` for graceful shutdown, and passes `pool` into handlers/repositories.
