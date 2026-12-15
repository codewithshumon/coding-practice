# Line-by-Line Explanation: `src/cmd/api/main.go`

> **Source file:** `src/cmd/api/main.go`

## Short Summary (TL;DR)
- **What it does:** Serves as the executable entry point of the application—creates a structured JSON logger (`log/slog`), loads config (`config.Load`), opens and verifies the PostgreSQL pool (`db.NewPool`), schedules clean pool shutdown (`defer pool.Close()`), and exits with code `1` on startup errors.
- **Why it is needed:** Keeping `main()` tiny and delegating startup to `run(logger) error` ensures `defer` cleanup always executes (because `os.Exit(1)` skips `defer` if called directly in the same function).
- **Real-world production rule:** Never put business logic or `log.Fatal`/`os.Exit` scattered inside packages. Keep `cmd/api/main.go` as the single **composition root** that wires config, logger, DB, and handlers together.

> **Compile fixes needed in your current `src/cmd/api/main.go`:**
> - Lines 13, 23, 30: Change `nill` → `nil` (one `l` in Go).
> - Line 34: Change `defer.pool.Close()` → `defer pool.Close()` (`defer` takes a space, not a dot).

---

## Complete Source Code

```go
package main

import (
	"context"
	"log/slog"
	"os"

	"github.com/shumon/go-nethttp/internal/config"
	"github.com/shumon/go-nethttp/internal/db"
)

func main() {
	logger := slog.New(slog.NewJSONHandler(os.Stdout, nil))

	if err := run(logger); err != nil {
		logger.Error("startup failed", "error", err)
		os.Exit(1)
	}
}

func run(logger *slog.Logger) error {
	cfg, err := config.Load()
	if err != nil {
		return err
	}

	ctx := context.Background()

	pool, err := db.NewPool(ctx, cfg.DatabaseURL)
	if err != nil {
		return err
	}
	defer pool.Close()

	logger.Info("Database connected", "env", cfg.Env)
	return nil
}
```

---

## Line-by-Line Breakdown

### Line 1: `package main`
- **What it is:** Special Go package declaration marking this directory as an executable binary, not a reusable library.
- **Why we use it like that:** In Go, only `package main` containing a `func main()` can be compiled into a runnable program (`go run ./cmd/api` or `go build ./cmd/api`). Placing it inside `cmd/api/` lets one repo build multiple binaries later (e.g., `cmd/api`, `cmd/worker`, `cmd/migrate`).
- **What it does:** Tells the Go compiler to produce an executable program starting at `main()`.
- **Easy way to understand it:** Like `if __name__ == "__main__":` in Python or the `"main": "src/index.js"` entry file in Node.js—except Go enforces the exact package name `main`.
- **Real-world production case example:** A Docker `Dockerfile` runs `go build -o /app/api ./cmd/api` to compile a single static binary from `cmd/api`, while a second `Dockerfile` builds `./cmd/worker` sharing the same `internal/` packages.

---

### Lines 3–10: `import ( ... )`
- **What it is:** Grouped import block listing Go standard library packages first, then a blank line, then your own internal project packages.
- **Why we use it like that:** Separates built-in Go tools from project/third-party modules so dependencies are readable at a glance.
- **What it does:** Imports 5 packages into `main.go`:
  - `context` — creates the root `context.Background()` passed into DB/server startup.
  - `log/slog` — Go's built-in structured logger (outputs JSON/key-value logs).
  - `os` — provides `os.Stdout` (where logs write) and `os.Exit(1)` (non-zero failure exit code).
  - `github.com/shumon/go-nethttp/internal/config` — your local config loader (`config.Load()`).
  - `github.com/shumon/go-nethttp/internal/db` — your local PostgreSQL pool builder (`db.NewPool(...)`).
- **Easy way to understand it:** Like the top of a Node.js `server.ts` entrypoint:
  ```ts
  import process from 'node:process';                 // built-in (like context, log/slog, os)
  import { loadConfig } from './internal/config';     // your local module
  import { newPool } from './internal/db';            // your local module
  ```
- **Real-world production case example:** In clean Go architecture, `cmd/api/main.go` is the one place allowed to import `config`, `db`, `repository`, `service`, and `handler` together to wire the app.

#### Line 4: `"context"`
- **What it is:** Standard library package for cancellation, deadlines, and request-scoped values.
- **Why we use it like that:** Startup tasks (DB ping, migrations, graceful shutdown) need a root context created in `main`/`run`.
- **What it does:** Provides `context.Background()`.
- **Easy way to understand it:** Like creating a top-level `AbortController` in Node.js that everything else derives child signals from.
- **Real-world production case example:** Later in Group 13, `context.Background()` gets upgraded to `signal.NotifyContext(context.Background(), syscall.SIGINT, syscall.SIGTERM)` for graceful shutdown.

#### Line 5: `"log/slog"`
- **What it is:** Go's official structured logging package added to the standard library (since Go 1.21).
- **Why we use it like that:** `fmt.Println` produces unstructured text that log tools (Datadog, Loki, CloudWatch) cannot easily filter or alert on; `slog` outputs machine-parseable JSON with zero external dependencies.
- **What it does:** Provides `slog.New`, `slog.NewJSONHandler`, `logger.Info`, and `logger.Error`.
- **Easy way to understand it:** Built-in Go equivalent of `pino` / `winston` in Node.js or `structlog` in Python (`logger.info("Database connected", env=cfg.env)`).
- **Real-world production case example:** In Kubernetes, Datadog/ELK automatically indexes JSON fields like `"level":"ERROR"` and `"env":"production"` so alerts trigger on error counts immediately.

#### Line 6: `"os"`
- **What it is:** Standard library OS interface package.
- **Why we use it like that:** Containers expect logs on `stdout` (`os.Stdout`) and non-zero exit codes (`os.Exit(1)`) when startup fails.
- **What it does:** Gives access to `os.Stdout` and `os.Exit(1)`.
- **Easy way to understand it:** Equivalent to `process.stdout` and `process.exit(1)` in Node.js, or `sys.stdout` and `sys.exit(1)` in Python.
- **Real-world production case example:** When `os.Exit(1)` runs on a bad DB connection, Docker/Kubernetes sees exit code `1` (`Error`), restarts the pod, and preserves the crash log.

#### Lines 8–9: `"github.com/shumon/go-nethttp/internal/config"` & `"github.com/shumon/go-nethttp/internal/db"`
- **What it is:** Full module-prefixed import paths to your own `internal` packages defined in `src/go.mod`.
- **Why we use it like that:** Go always uses absolute module paths (starting with the module name from `go.mod`), never fragile relative imports like `../../internal/config`.
- **What it does:** Makes `config.Load` and `db.NewPool` callable inside `main.go`.
- **Easy way to understand it:** Like TypeScript `tsconfig` path aliases (`@internal/config`, `@internal/db`) that work identically no matter which subfolder imports them.
- **Real-world production case example:** Refactoring file locations inside `cmd/` never breaks relative `../..` paths.

---

### Line 12: `func main() {`
- **What it is:** The mandatory entry-point function of every executable Go binary.
- **Why we use it like that:** Go automatically calls `main()` with no arguments and no return value when the program starts.
- **What it does:** Initializes the logger, invokes `run(logger)`, and exits with code `1` if `run` returns an error.
- **Easy way to understand it:** Like `async function main() { ... } main();` in Node.js or `def main():` in Python.
- **Real-world production case example:** Keeping `main()` under ~10 lines is a well-known senior Go pattern (`run()` pattern) so startup & shutdown stay testable and `defer`s never get skipped.

---

### Line 13: `logger := slog.New(slog.NewJSONHandler(os.Stdout, nil))`
- **What it is:** Creates a `*slog.Logger` backed by a JSON handler writing to standard output (`os.Stdout`) with default options (`nil`).
- **Why we use it like that:** Writing JSON to `os.Stdout` follows 12-Factor logging (the app never manages rotating log files on disk—the container/OS runtime collects `stdout`). Passing `nil` uses default options (`LevelInfo`, standard timestamps).
- **What it does:** Allocates `logger`, which outputs lines like `{"time":"...","level":"INFO","msg":"Database connected","env":"development"}`.
- **Easy way to understand it:** Exact equivalent of `const logger = pino();` in Node.js (JSON to stdout by default).
- **Real-world production case example:** Later you can pass `&slog.HandlerOptions{Level: ...}` driven by `cfg.LogLevel` so prod logs `INFO` and dev logs `DEBUG`.

---

### Lines 15–18: `if err := run(logger); err != nil { logger.Error("startup failed", "error", err); os.Exit(1) }`
- **What it is:** Calls `run(logger)`, checks if an error occurred, logs it structurally, and exits the OS process with failure status `1`.
- **Why we use it like that:** Moving all initialization into `run()` solves a classic Go trap: **`os.Exit(1)` terminates the program immediately WITHOUT running any `defer` statements** in `main()`. When `run()` returns an error instead, all `defer`s inside `run()` execute first, and *then* `main()` calls `os.Exit(1)`.
- **What it does:**
  - `if err := run(logger); err != nil` — executes `run` and scopes `err` to this `if` block.
  - `logger.Error("startup failed", "error", err)` — logs structured JSON with `"level":"ERROR"` and `"error":"..."`.
  - `os.Exit(1)` — terminates the process with exit code `1` (failure).
- **Easy way to understand it:** Like wrapping an Express/FastAPI `main()` in a top-level `try/catch`:
  ```js
  try {
    await run(logger);
  } catch (err) {
    logger.error({ err }, "startup failed");
    process.exit(1);
  }
  ```
- **Real-world production case example:** Prevents Kubernetes from silently thinking a crashed container succeeded (exit code `0`)—exit code `1` triggers CrashLoopBackOff alerts immediately.

---

### Line 21: `func run(logger *slog.Logger) error {`
- **What it is:** Helper function encapsulating the entire app startup and returning an `error`.
- **Why we use it like that:** Because it returns `error` (instead of calling `os.Exit`), `defer` cleanup runs reliably, errors bubble up cleanly with `if err != nil { return err }`, and you can even test `run(...)` in unit/integration tests!
- **What it does:** Accepts the initialized `*slog.Logger` and orchestrates config loading, DB connection, and cleanup.
- **Easy way to understand it:** Like `async function bootstrap(logger): Promise<void>` in NestJS/Node.js.
- **Real-world production case example:** In production HTTP servers, `run()` starts the DB pool, worker pool, HTTP server, waits for `SIGINT`/`SIGTERM`, shuts down gracefully, and returns any shutdown error to `main()`.

---

### Lines 22–25: `cfg, err := config.Load()` + `if err != nil { return err }`
- **What it is:** Loads and validates environment configuration, returning early if anything is missing or invalid.
- **Why we use it like that:** Fail fast—there is zero point attempting a database connection if `DATABASE_URL` or `API_KEY` failed validation.
- **What it does:** Calls `config.Load()`; if `err != nil`, immediately exits `run()` returning `err` to `main()` (which logs it and exits `1`).
- **Easy way to understand it:** Like calling `const cfg = loadConfig();` at the top of `server.js` before connecting to Postgres.
- **Real-world production case example:** Stops a misconfigured container in milliseconds before it ever tries connecting to the wrong database or starting HTTP traffic.

---

### Line 27: `ctx := context.Background()`
- **What it is:** Creates an empty, non-nil, never-canceled root `context.Context`.
- **Why we use it like that:** `db.NewPool` requires a `ctx` parameter so it can derive a 5-second ping timeout context (`context.WithTimeout(ctx, 5*time.Second)`). You only create `context.Background()` at top-level entry points (`main`/`run`) or tests—never inside repositories/services.
- **What it does:** Returns the root context value `ctx`.
- **Easy way to understand it:** Like the root `AbortSignal` / empty request-independent context at the top of a Node.js `bootstrap()` script.
- **Real-world production case example:** In a CLI tool or startup script, `context.Background()` is the standard starting context; in an HTTP server, you wrap it with `signal.NotifyContext` so `Ctrl+C` / `SIGTERM` cancels it automatically.

---

### Lines 29–32: `pool, err := db.NewPool(ctx, cfg.DatabaseURL)` + `if err != nil { return err }`
- **What it is:** Initializes the tuned PostgreSQL connection pool and verifies connectivity via `Ping`, returning early if Postgres is unreachable.
- **Why we use it like that:** Passes `cfg.DatabaseURL` explicitly (dependency injection) and checks `err != nil` immediately so the app never starts in a broken state.
- **What it does:** Opens up to 25 pooled connections, pings Postgres within 5 seconds, and returns `*pgxpool.Pool` (or aborts `run()` with the wrapped DB error).
- **Easy way to understand it:** Like `const pool = await createDbPool(cfg.databaseUrl);` at the top of a Node.js/FastAPI server startup.
- **Real-world production case example:** Catches wrong Postgres passwords, firewall blocks, or stopped DB containers before opening port `5000`/`8080` to load-balancer traffic.

---

### Line 34: `defer pool.Close()`
- **What it is:** Schedules `pool.Close()` to run automatically when `run()` returns (right after `db.NewPool` succeeds).
- **Why we use it like that:** Placing `defer pool.Close()` immediately on the line after `if err != nil { return err }` guarantees that no matter how `run()` exits later (normal return or error), every open Postgres TCP connection and background pool goroutine is closed cleanly.
- **What it does:** Registers `pool.Close()` on Go's function-exit stack; when `run()` hits `return nil` (or any later `return err`), `pool.Close()` executes automatically.
- **Easy way to understand it:** Like `try { ... } finally { await pool.end(); }` in JavaScript or FastAPI's `lifespan` `yield` cleanup (`pool.close()` after `yield`)—except `defer` sits right next to where the resource was opened!
- **Real-world production case example:** During rolling deploys in Kubernetes, closing the pool on exit prevents `"unexpected EOF on client connection"` noise in Postgres logs and avoids exhausting `max_connections` while old pods terminate.

---

### Line 36: `logger.Info("Database connected", "env", cfg.Env)`
- **What it is:** Emits an `INFO`-level structured JSON log entry with message `"Database connected"` and an extra key-value attribute `"env": cfg.Env`.
- **Why we use it like that:** Structured key-value pairs (`"env", cfg.Env`) are cleaner and easier to search in log aggregators than string interpolation like `fmt.Sprintf("Database connected in %s", cfg.Env)`.
- **What it does:** Prints `{"time":"...","level":"INFO","msg":"Database connected","env":"development"}` to `os.Stdout`.
- **Easy way to understand it:** Exact equivalent of `logger.info({ env: cfg.env }, "Database connected")` in Pino (Node.js) or `logger.info("Database connected", env=cfg.env)` in `structlog` (Python).
- **Real-world production case example:** Ops dashboards can filter logs by `env="production"` AND `msg="Database connected"` during rollouts to confirm every new container connected cleanly.

---

### Line 38: `return nil`
- **What it is:** Returns `nil` error from `run()`, signaling successful completion.
- **Why we use it like that:** Returning `nil` triggers all deferred cleanups (`defer pool.Close()`) in `run()`, then tells `main()` there were no errors so the process exits cleanly with status `0`.
- **What it does:** Closes the DB pool via `defer`, returns `nil` to `main()`, and lets `main()` finish normally.
- **Easy way to understand it:** Like reaching the end of `async function run()` without throwing—Node/Python finishes cleanup in `finally` and exits with code `0`.
- **Real-world production case example:** Right now this smoke test verifies config + Postgres and exits `0`; in Group 1, right before `return nil`, you'll replace the exit with `srv.ListenAndServe()` so the HTTP server stays running!
