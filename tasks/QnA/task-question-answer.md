# Learning Q&A Log — Senior Go (`net/http`)

> Concise Q&A summaries for questions asked while building the project manually.

---

## 1. Go Modules (`go mod init`), Latest Version & `pkg.go.dev`

**Q: What is `go mod init github.com/shumon/go-nethttp` if I don't have that GitHub repo? Can I use `practice.com/net-http-go`, `practice/net-http-go`, or `practice`?**
- The module name in `go.mod` is just a **unique import prefix/namespace**—Go does **not** verify or contact GitHub during `go mod init`.
- Locally, all of these work in Go (`go1.27.4`):
  - `go mod init github.com/codewithshumon/go-nethttp` *(best real-world & portfolio habit)*
  - `go mod init practice.com/net-http-go` *(valid domain-style local module)*
  - `go mod init practice/net-http-go` or `go mod init practice` *(valid for local-only apps)*

**Q: What are the main Go module path syntax rules?**
- Allowed characters: lowercase `a-z`, `0-9`, `-`, `_`, `.`, `/`.
- Never include `http://` or `https://`, no double slashes (`//`), no leading `.` segments (`.hidden`, `..`), and no leading `-` in the first segment.
- Do not end with `/v1` or `/v02` (`/v2+` only for major version 2+).
- Avoid single-word stdlib names (`fmt`, `http`, `net`, `os`).

**Q: What is the latest Go version?**
- **`go1.27.4`** (installed locally and set in `go.mod`).

**Q: How do `go get`, `proxy.golang.org`, `pkg.go.dev`, and Go's "dot rule" work?**
- **No central upload registry (unlike PyPI / npm):** You don't upload builds—you push Git code/tags to GitHub, and the **module path itself is the download address**.
- **`proxy.golang.org` & `sum.golang.org`:** When someone runs `go get github.com/codewithshumon/...`, the proxy fetches and caches the Git tag and verifies its checksum. Private company repos use `GOPRIVATE` to bypass the public proxy.
- **`pkg.go.dev`:** Go's public docs site; it automatically generates documentation from public modules fetched via the proxy.
- **Why the dot (`.`) rule exists:**
  - **No dot in first segment** (`fmt`, `net/http`, or local `practice`) = Standard Library or local-only module.
  - **Dot in first segment** (`github.com/...`, `practice.com/...`) = External downloadable module with a domain address.
  - Naming a module `practice` (no dot) works locally on your machine, but remote `go get practice` would be rejected because it has no domain to fetch from.
- **Real-world best practice:** Companies use their real Git path (`github.com/<org>/<service>`); for your own GitHub (`github.com/codewithshumon`), use `github.com/codewithshumon/<repo-name>` (you can update line 1 of `go.mod` anytime before adding internal imports).

---

## 2. Docker Compose (`docker-compose.yml`) Common Fixes for PostgreSQL

**Q: What needs to be fixed in a PostgreSQL `docker-compose.yml` so `docker compose up -d` and healthchecks work?**
- **Image name:** Must be `postgres:16-alpine` (not `16-alpine service`).
- **Database name consistency:** `POSTGRES_DB` and the healthcheck `pg_isready -U postgres -d go_db` must use the exact same DB name (`go_db`, not `go_bd` in one and `go_db` in the other).
- **Container & volume naming:** Use `container_name: postgres`, mount to `/var/lib/postgresql/data` (single `s`, not `postgressql`), and declare the named volume (`pgdata:`) in the top-level `volumes:` block at the bottom of `docker-compose.yml`.
- **Healthcheck timings:** Adding `interval: 5s`, `timeout: 5s`, and `retries: 5` ensures Compose retries cleanly while Postgres initializes.

---

## 3. Docker Volumes & Healthcheck — How They Work

**Q: What are `volumes` in `docker-compose.yml`, and how do they work?**
- **Why needed:** Containers are temporary—if a container is deleted or recreated (`docker compose down`), data saved only inside it is lost.
- **What `pgdata:/var/lib/postgresql/data` does:** Creates a persistent Docker-managed folder (`pgdata`) outside the container and plugs it into the exact directory where PostgreSQL stores tables and rows (`/var/lib/postgresql/data`).
- **Why `volumes:` appears twice:**
  - Under the `postgres` service (`volumes: - pgdata:/var/lib/postgresql/data`) = *attach `pgdata` into this container path*.
  - At the bottom (`volumes:\n  pgdata:`) = *tell Docker to create/manage this named volume*.
- **Persistence rule:** `docker compose down` keeps your data safe in `pgdata`; only `docker compose down -v` deletes the volume.

**Q: What is `healthcheck`, how does it work, and why is it needed?**
- **Why needed:** Docker marks a container `Up` immediately when it starts, even if PostgreSQL inside is still booting for 2–3 seconds and cannot accept SQL connections yet.
- **How each field works:**
  - `test: ["CMD-SHELL", "pg_isready -U postgres -d go_db"]` — runs Postgres's readiness tool inside the container to verify `go_db` is actually accepting connections.
  - `interval: 5s` — re-runs the check every 5 seconds.
  - `timeout: 5s` — marks the check as failed if it hangs past 5 seconds.
  - `retries: 5` — marks the container `unhealthy` only after 5 consecutive failures.
- **Real benefit:** Shows `(healthy)` in `docker compose ps` and lets dependent services (like a Go `api` container) wait with `depends_on: postgres: condition: service_healthy`.


---

## 4. Docker Postgres Error: `FATAL: role "postgres" does not exist`

**Q: Why does `psql -U postgres -d go_db` fail with `role "postgres" does not exist` even though `docker compose ps` shows `(healthy)`?**
- **Root cause:** The named volume (`coding-practice_pgdata`) already existed from an earlier run/branch with a different database user. When Postgres starts with a non-empty volume, it logs `"PostgreSQL Database directory appears to contain a database; Skipping initialization"` and ignores `POSTGRES_USER`, `POSTGRES_PASSWORD`, and `POSTGRES_DB`.
- **Why it still says `(healthy)`:** `pg_isready` only checks whether the Postgres server is listening and accepting connection attempts; it exits `0` even if the role doesn't exist.
- **How to fix:**
  - **If you don't need the old volume data:** Run `docker compose down -v && docker compose up -d` so Postgres initializes a fresh `postgres` role and `go_db`.
  - **If you want to keep the old volume data:** Rename the volume in `docker-compose.yml` (e.g., `go_pgdata` instead of `pgdata`) and run `docker compose up -d`.


---

## 5. Typed Configuration Loader in Go (`internal/config/config.go`)

**Q: How should `internal/config/config.go` be structured to load `.env`, apply defaults, and fail fast?**
- **Struct over globals:** Define `type Config struct` with typed fields (`Host`, `Port`, `Env`, `LogLevel`, `DatabaseURL`, `APIKey` as `string`; `ReadTimeout`, `WriteTimeout`, `IdleTimeout` as `time.Duration`) instead of reading `os.Getenv` randomly across handlers.
- **Optional `.env` loading:** Call `_ = godotenv.Load("../.env", ".env")` in `Load()` so local runs from `src/` find the root `.env`, while production containers (which inject real OS env vars without a `.env` file) don't crash on a missing `.env`.
- **Small helper for defaults:** Write `getEnv(key, fallback string) string` (and optionally `getDuration(key string, fallback time.Duration)`) to keep `Load()` clean without repetitive `if` blocks.
- **Fail fast at startup:** Explicitly validate required fields (`DATABASE_URL`, `API_KEY`) and return an error if empty so the server refuses to boot with broken config rather than failing later at runtime.
- **Full line-by-line guide:** See [config-go-explain.md](./config-go-explain.md) for every line, why it's written that way, and real-world production examples.


---

## 6. PostgreSQL Connection Pool (`internal/db/db.go`)

**Q: How should `internal/db/db.go` create and verify a production `pgxpool.Pool`?**
- **Parse first with `pgxpool.ParseConfig`:** Lets you tune pool limits (`MaxConns`, `MinConns`, `MaxConnLifetime`, `MaxConnIdleTime`) before opening connections.
- **Create with `pgxpool.NewWithConfig(ctx, cfg)`:** `pgxpool` is concurrency-safe for multiple HTTP handler goroutines (unlike a single `*pgx.Conn`).
- **Verify immediately with a bounded `Ping`:** Run `pool.Ping(pingCtx)` using a `5 * time.Second` `context.WithTimeout` so startup fails fast if Postgres is unreachable.
- **Close on failed ping:** If `pool.Ping` returns an error, call `pool.Close()` before returning the error so background pool goroutines do not leak.
- **Full line-by-line guide:** See [db-go-explain.md](./db-go-explain.md) for every line, why it's written that way, and real-world production examples.


---

## 7. Entry Point & DB Smoke Test (`cmd/api/main.go`)

**Q: How should `cmd/api/main.go` wire `config`, `db.NewPool`, and `log/slog` cleanly?**
- **Use a `run(logger *slog.Logger) error` helper:** Calling `os.Exit(1)` or `log.Fatal` directly inside `main()` skips all `defer` statements. Returning an `error` from `run()` guarantees `defer pool.Close()` runs cleanly before `main()` exits with status `1`.
- **Structured logging with `log/slog`:** Initialize a handler (`slog.NewJSONHandler(os.Stdout, nil)`) once at startup and pass structured key-value fields (`"env"`, cfg.Env, `"error"`, err) instead of plain `fmt.Println`.
- **Root context:** Create `ctx := context.Background()` at the entry point and pass it down to `db.NewPool(ctx, cfg.DatabaseURL)`.
- **Full line-by-line guide:** See [main-go-explain.md](./main-go-explain.md) for every line, why it's written that way, and real-world production examples.
