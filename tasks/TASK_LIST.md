# Senior Go (`net/http`) Learning Lab — Mini-Step Task Checklist (PostgreSQL Edition)

> **How to use:** Work through **one mini-task at a time**, in exact order.
> Each mini-task tells you **what file to create/edit**, **what exact code/behavior to write**, and **how to verify it** via `curl`, `psql`, or `go test`.
> Mark `[x]` **only after** you write the code manually and see the verification pass.
>
> **Workspace Layout:**
> - **Project Root (`.`):** `docker-compose.yml`, `.gitignore`, `.env`, `.env.example`, `Makefile`, `tasks/`
> - **Main Go Backend (`src/`):** `src/go.mod`, `src/cmd/`, `src/internal/`, `src/migrations/`
> - **Docker Postgres:** container `postgres`, user `postgres`, database `go_db`
>
> **Rules:**
> - **No third-party web frameworks** (no Echo, Gin, Chi) — pure standard library `net/http` (Go 1.22+ routing).
> - **No fake in-memory storage** — real PostgreSQL in Docker from Group 0 using `pgx/v5`.
> - **Build everything manually** — do not skip the verification commands; run `-race` on tests.

---

## Group 0 — Project Setup + Docker + PostgreSQL + Config

### [x] Task 0.1: Create the `src/` backend folder and initialize Go module
- Inside project root (`coding-practice/`):
  ```bash
  mkdir -p src
  cd src
  go mod init github.com/shumon/go-nethttp
  ```
- Verify `src/go.mod` exists (`cat src/go.mod` shows `module github.com/shumon/go-nethttp` and `go 1.27.4`).

### [x] Task 0.2: Create `.gitignore` in project root
- File: `.gitignore` ignoring:
  - `bin/`, `tmp/`, `*.exe`, `*.test`, `*.out`, `.env`, `.vscode/`, `.idea/`, `.DS_Store`.

### [ ] Task 0.3: Create / fix `docker-compose.yml` in project root
- File: `docker-compose.yml` with a `postgres:16-alpine` service:
  - `image: postgres:16-alpine`
  - `container_name: postgres`
  - Env: `POSTGRES_USER: postgres`, `POSTGRES_PASSWORD: postgres`, `POSTGRES_DB: go_db`
  - Port: `"5432:5432"`
  - Named volume: `pgdata:/var/lib/postgresql/data` (plus top-level `volumes: pgdata:`)
  - Healthcheck: `test: ["CMD-SHELL", "pg_isready -U postgres -d go_db"]` with `interval: 5s`, `timeout: 5s`, `retries: 5`

### [ ] Task 0.4: Start PostgreSQL and verify health
- Run from project root:
  ```bash
  docker compose up -d
  docker compose ps
  ```
- Verify status shows `(healthy)`.

### [ ] Task 0.5: Verify direct `psql` connection
- Run:
  ```bash
  docker exec -it postgres psql -U postgres -d go_db -c "SELECT 1;"
  ```
- Verify it returns `1`.

### [ ] Task 0.6: Create `.env` and `.env.example` in project root
- Create `.env.example` (committed) and `.env` (gitignored) at project root with:
  ```env
  HOST=127.0.0.1
  PORT=8080
  ENV=development
  LOG_LEVEL=debug
  DATABASE_URL=postgres://postgres:postgres@127.0.0.1:5432/go_db?sslmode=disable
  API_KEY=dev-secret-key
  ```

### [ ] Task 0.7: Create idiomatic Go project folders inside `src/`
- Run from project root:
  ```bash
  mkdir -p src/cmd/api src/internal/config src/internal/db src/internal/model src/internal/repository src/internal/service src/internal/handler src/internal/middleware src/internal/worker src/migrations
  ```

### [ ] Task 0.8: Install `pgx/v5` and env loader inside `src/`
- Run:
  ```bash
  cd src
  go get github.com/jackc/pgx/v5/pgxpool
  go get github.com/joho/godotenv
  ```

### [ ] Task 0.9: Create `src/internal/config/config.go`
- Define `type Config struct` with fields:
  - `Host`, `Port`, `Env`, `LogLevel`, `DatabaseURL`, `APIKey`
  - `ReadTimeout`, `WriteTimeout`, `IdleTimeout` (`time.Duration`)
- Write `func Load() (*Config, error)`:
  - Call `godotenv.Load("../.env", ".env")` (works when running inside `src/` while `.env` sits in project root; ignore missing `.env` in prod, fail if required vars like `DATABASE_URL` or `API_KEY` are empty).
  - Parse defaults (`HOST=127.0.0.1`, `PORT=8080`, etc.).

### [ ] Task 0.10: Create `src/internal/db/db.go` — connection pool
- Write `func NewPool(ctx context.Context, databaseURL string) (*pgxpool.Pool, error)`:
  - Parse config with `pgxpool.ParseConfig(databaseURL)`
  - Configure senior pool defaults:
    - `MaxConns = 25`
    - `MinConns = 5`
    - `MaxConnLifetime = 30 * time.Minute`
    - `MaxConnIdleTime = 5 * time.Minute`
  - Create pool with `pgxpool.NewWithConfig(ctx, cfg)`
  - Run `pool.Ping(ctx)` with a 5-second timeout context before returning.

### [ ] Task 0.11: Create `src/cmd/api/main.go` (minimal DB ping test)
- Load config via `config.Load()`, create `ctx := context.Background()`, open `db.NewPool(...)`, defer `pool.Close()`, and log `"Database connected"` using `log/slog`.
- Run from `src/`: `go run ./cmd/api` and verify it connects cleanly and exits without error.

### [ ] Task 0.12: Create `Makefile` in project root
- Add targets:
  - `run`: `cd src && go run ./cmd/api`
  - `test`: `cd src && go test -race -v ./...`
  - `db-up`: `docker compose up -d`
  - `db-down`: `docker compose down`
  - `psql`: `docker exec -it postgres psql -U postgres -d go_db`

---

## Group 1 — First `net/http` Server & Go 1.22+ `ServeMux`

### [ ] Task 1.1: Create `src/internal/handler/health.go`
- Define `type HealthHandler struct` holding `*pgxpool.Pool` (no global DB variables!).
- Add `NewHealthHandler(pool *pgxpool.Pool) *HealthHandler`.
- Add `Hello(w http.ResponseWriter, r *http.Request)`:
  - Set `Content-Type: application/json`, write `200 OK`, return `{"message":"Hello, Senior Go!"}`.
- Add `Health(w http.ResponseWriter, r *http.Request)`:
  - Create a 2-second timeout child context from `r.Context()`.
  - Call `pool.Ping(ctx)`:
    - If error: return `503 Service Unavailable` with `{"status":"unhealthy"}`.
    - If ok: return `200 OK` with `{"status":"ok"}`.

### [ ] Task 1.2: Wire `http.ServeMux` and `http.Server` in `src/cmd/api/main.go`
- Create `mux := http.NewServeMux()`.
- Register exact root route using Go 1.22+ syntax:
  - `mux.HandleFunc("GET /{$}", healthHandler.Hello)` *(note: `/{$}` matches ONLY `/`, whereas `/` is a catch-all!)*.
  - `mux.HandleFunc("GET /healthz", healthHandler.Health)`
- Create `&http.Server{...}` explicitly (never use `http.ListenAndServe` in production!):
  - `Addr: fmt.Sprintf("%s:%s", cfg.Host, cfg.Port)`
  - `Handler: mux`
  - `ReadHeaderTimeout: 5 * time.Second` *(protects against Slowloris attacks)*
  - `ReadTimeout: 10 * time.Second`
  - `WriteTimeout: 10 * time.Second`
  - `IdleTimeout: 60 * time.Second`

### [ ] Task 1.3: Start server and test endpoints
- Run `make run` (from project root).
- Test in another terminal:
  ```bash
  curl -i http://127.0.0.1:8080/
  curl -i http://127.0.0.1:8080/healthz
  curl -i http://127.0.0.1:8080/unknown     # should be 404 (not caught by Hello!)
  curl -i -X POST http://127.0.0.1:8080/   # should be 405 Method Not Allowed
  ```

### [ ] Task 1.4: Test `503` unhealthy behavior
- Temporarily stop Postgres (`docker compose stop postgres`), call `curl -i http://127.0.0.1:8080/healthz`, verify `503`, then restart Postgres (`docker compose start postgres`).

---

## Group 2 — JSON Helpers, PostgreSQL Schema & Full CRUD

### [ ] Task 2.1: Create `src/migrations/001_create_items.sql`
- Write SQL to create `items` table:
  - `id BIGSERIAL PRIMARY KEY`
  - `name TEXT NOT NULL`
  - `price NUMERIC(10,2) NOT NULL CHECK (price >= 0)`
  - `description TEXT` *(nullable)*
  - `in_stock BOOLEAN NOT NULL DEFAULT TRUE`
  - `created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()`
  - `updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()`
- Apply migration (from project root):
  ```bash
  docker exec -i postgres psql -U postgres -d go_db < src/migrations/001_create_items.sql
  ```
- Verify table via `\d items` inside `make psql`.

### [ ] Task 2.2: Create `src/internal/handler/json.go` — strict JSON helpers
- Write `writeJSON(w http.ResponseWriter, status int, data any) error`:
  - Encode JSON to buffer first (or handle encode error cleanly) so you don't send `200` and fail mid-stream.
  - Set `w.Header().Set("Content-Type", "application/json")` **before** `w.WriteHeader(status)`.
- Write `readJSON(w http.ResponseWriter, r *http.Request, dst any) error`:
  - Wrap `r.Body` with `http.MaxBytesReader(w, r.Body, 1<<20)` (1 MB limit).
  - Use `dec := json.NewDecoder(r.Body)` and `dec.DisallowUnknownFields()`.
  - Decode into `dst` and verify there isn't a second JSON object after the first (`dec.Decode(&struct{}{})` must return `io.EOF`).

### [ ] Task 2.3: Create `src/internal/model/item.go`
- Define:
  - `Item` (DB/domain struct: `ID int64`, `Name string`, `Price float64`, `Description *string`, `InStock bool`, `CreatedAt time.Time`, `UpdatedAt time.Time`)
  - `CreateItemRequest` (`Name`, `Price`, `Description *string`, `InStock *bool`)
  - `UpdateItemRequest` (for `PUT` — full replacement fields)
  - `PatchItemRequest` (for `PATCH` — all pointer fields `*string`, `*float64`, `*bool` so we know what was omitted vs zero value)

### [ ] Task 2.4: Create `src/internal/repository/item_repo.go` — struct & `Create`
- Define `type ItemRepository struct` wrapping `*pgxpool.Pool`.
- Define `var ErrNotFound = errors.New("item not found")`.
- Implement `Create(ctx context.Context, req model.CreateItemRequest) (*model.Item, error)` using `INSERT INTO items ... RETURNING ...` and `pool.QueryRow(ctx, ...).Scan(...)`.

### [ ] Task 2.5: Add `List` and `GetByID` to `src/internal/repository/item_repo.go`
- `List(ctx context.Context) ([]model.Item, error)` — query all ordered by `id`, always close `rows.Close()` and check `rows.Err()`.
- `GetByID(ctx context.Context, id int64) (*model.Item, error)` — map `pgx.ErrNoRows` to `ErrNotFound`.

### [ ] Task 2.6: Add `Update` (`PUT`), `Patch` (`PATCH`), and `Delete` to `src/internal/repository/item_repo.go`
- `Update(ctx context.Context, id int64, req model.UpdateItemRequest) (*model.Item, error)` — update all fields + `updated_at = NOW()`.
- `Patch(ctx context.Context, id int64, req model.PatchItemRequest) (*model.Item, error)` — use `COALESCE($1, name)` pattern or dynamic query so `nil` pointers preserve existing DB values.
- `Delete(ctx context.Context, id int64) error` — check `tag.RowsAffected() == 0` → return `ErrNotFound`.

### [ ] Task 2.7: Create `src/internal/handler/item_handler.go` — `Create` & `List`
- `POST /items`: decode `CreateItemRequest`, validate `Name != ""` and `Price >= 0`, call `repo.Create`, return `201 Created`.
- `GET /items`: call `repo.List`, return `200 OK` (return `[]` not `null` when empty!).

### [ ] Task 2.8: Add `GetByID`, `Update`, `Patch`, `Delete` to `src/internal/handler/item_handler.go`
- Extract `{id}` with `r.PathValue("id")` and `strconv.ParseInt(..., 10, 64)`. Invalid ID → `400 Bad Request`.
- `GET /items/{id}` → `200` or `404`.
- `PUT /items/{id}` → `200` or `404`.
- `PATCH /items/{id}` → `200` or `404`.
- `DELETE /items/{id}` → `204 No Content` (`w.WriteHeader(http.StatusNoContent)` with no body!) or `404`.

### [ ] Task 2.9: Register CRUD routes in `src/cmd/api/main.go`
- Register:
  - `GET /items`
  - `POST /items`
  - `GET /items/{id}`
  - `PUT /items/{id}`
  - `PATCH /items/{id}`
  - `DELETE /items/{id}`

### [ ] Task 2.10: Test full CRUD manually with `curl` + `psql`
- Create 2 items (`POST /items`) → verify `201`.
- List (`GET /items`) → verify JSON array.
- Get one (`GET /items/1`) and missing (`GET /items/999` → `404`).
- Partial update (`PATCH /items/1` with `{"name":"Gaming Laptop"}`) → verify price stayed intact.
- Full replace (`PUT /items/1`) → verify all fields updated.
- Delete (`DELETE /items/1`) → verify `204` and empty body.
- Check rows directly in `psql`: `SELECT * FROM items;`.

---

## Group 3 — Go 1.22+ `net/http` Routing & Path Parameters Deep Dive

### [ ] Task 3.1: Create `src/internal/handler/routing_demo.go`
- Add `GetUserByID`: `GET /users/{id}` — parse `r.PathValue("id")` as `int64`, return `400` on `/users/abc`.
- Add `GetUserProfile`: `GET /users/{username}/profile` — string path param.

### [ ] Task 3.2: Multiple path parameters
- Add `GetOrgRepo`: `GET /orgs/{org}/repos/{repo}` — read both `r.PathValue("org")` and `r.PathValue("repo")` and return JSON.

### [ ] Task 3.3: Wildcard / remainder path parameter `{path...}`
- Add `GetFiles`: `GET /files/{path...}` — captures multi-segment paths like `/files/docs/2026/report.pdf`.
- Test both single-segment and multi-segment paths with `curl`.

### [ ] Task 3.4: Constrained enum path parameter
- Add `GetCatalog`: `GET /catalog/{category}` — allow only `"books"`, `"movies"`, `"music"`; return `400` for anything else (e.g., `/catalog/games`).

### [ ] Task 3.5: Understand `ServeMux` precedence & `405` behavior
- Register routes in `src/cmd/api/main.go` and test:
  - `HEAD /items` (Go 1.22+ automatically matches `GET` routes for `HEAD`!)
  - `DELETE /users/1` (returns `405 Method Not Allowed` with `Allow: GET, HEAD` header — verify with `curl -i`).

---

## Group 4 — Query Parameters & DB-Backed Filtering

### [ ] Task 4.1: Create `src/internal/handler/query_demo.go` — required & default query params
- Add `GET /search`: read `q := r.URL.Query().Get("q")` (if empty → `400`), `page` (default `1`).
- Test `/search?q=laptop` (`200`) and `/search` (`400`).

### [ ] Task 4.2: Validated pagination (`page` & `limit`)
- Update `GET /items` (or add `GET /items/paginated`):
  - Parse `limit` (default `10`, must be `1..100`) and `offset`/`page` (must be `>= 1`).
  - Add `LIMIT $1 OFFSET $2` in `src/internal/repository/item_repo.go`.
  - Test `limit=200` → `400`.

### [ ] Task 4.3: Dynamic PostgreSQL filtering (Zero SQL Injection)
- Add `GET /items/filter?name=...&max_price=...&in_stock=...`:
  - Build dynamic `WHERE 1=1` clauses appending `AND name ILIKE $N`, `AND price <= $N`, `AND in_stock = $N` with an `args []any` slice.
  - Never concatenate user strings into SQL!
  - Test single filters and combined filters with `curl`.

### [ ] Task 4.4: Multi-value query param (`?ids=1&ids=3`)
- Add `GET /items/by-ids`:
  - Read `r.URL.Query()["ids"]`, parse to `[]int64`.
  - Query PostgreSQL using `WHERE id = ANY($1)`.
  - Test `curl "http://127.0.0.1:8080/items/by-ids?ids=1&ids=3"`.

---

## Group 5 — Strict Request Decoding, Nested Structs & Validation

### [ ] Task 5.1: Create `src/migrations/002_create_users.sql`
- Table `users`: `id BIGSERIAL PRIMARY KEY`, `username TEXT UNIQUE NOT NULL`, `email TEXT UNIQUE NOT NULL`, `password_hash TEXT NOT NULL`, `role TEXT NOT NULL DEFAULT 'user'`, `created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()`.
- Apply migration to Docker Postgres (`docker exec -i postgres psql -U postgres -d go_db < src/migrations/002_create_users.sql`) and verify with `\d users`.

### [ ] Task 5.2: Create nested structs + custom validator helper
- Create `src/internal/model/user.go`:
  - `Address` (`Street`, `City`, `ZipCode`)
  - `RegisterUserRequest` (`Username`, `Email`, `Password`, `Address`, `Tags []string`)
- Create a `ValidationErrors` map (`map[string]string`) returning `422 Unprocessable Entity` with per-field errors.

### [ ] Task 5.3: Test strict JSON decoder traps
- Add `POST /users/register` using `readJSON` + validator.
- Test with `curl` and verify rejection (`400`/`422`) for:
  1. Unknown field (`{"extra": 123}`)
  2. Trailing garbage after JSON (`{"name":"a"}{"name":"b"}`)
  3. Empty body
  4. Payload > 1 MB (`MaxBytesReader` error → `413 Request Entity Too Large`)
  5. Invalid email / short password (`422`).

---

## Group 6 — Response DTOs & `http.ResponseWriter` Internals

### [ ] Task 6.1: Never leak DB columns in API responses
- Define `UserResponse` in `src/internal/model/user.go` without `PasswordHash` (`json:"-"` on `User.PasswordHash` AND a dedicated response struct).
- Implement `UserRepository.Create` (hash password with `golang.org/x/crypto/bcrypt`) and `POST /users`.
- Verify `password_hash` exists in `psql` (`SELECT * FROM users;`) but NEVER appears in HTTP responses.

### [ ] Task 6.2: Handle optional/omitted JSON fields (`omitempty` vs pointers)
- Create a small response demo endpoint comparing `string` vs `*string` with `omitempty` when a DB column is `NULL`.

### [ ] Task 6.3: Build `statusResponseWriter` wrapper
- Create `src/internal/middleware/response_writer.go`:
  - Embed `http.ResponseWriter`, track `StatusCode int` (default `200`) and `BytesWritten int`.
  - Override `WriteHeader(code int)` (guard against double `WriteHeader` calls!) and `Write(b []byte)`.
  - Implement `Unwrap() http.ResponseWriter` so Go 1.20+ `http.ResponseController` (Flusher, Hijacker, deadlines) continues to work through your wrapper!

---

## Group 7 — Headers, Cookies & Redirects

### [ ] Task 7.1: Read request headers
- Add `GET /whoami` → read `r.Header.Get("User-Agent")` and `r.Header.Get("X-Request-Id")`.

### [ ] Task 7.2: Read & set secure cookies
- Add `GET /set-cookie` → use `http.SetCookie(w, &http.Cookie{Name: "session_id", Value: "hello123", Path: "/", HttpOnly: true, SameSite: http.SameSiteLaxMode})`.
- Add `GET /read-cookie` → use `r.Cookie("session_id")` (handle `http.ErrNoCookie` → `401`/`400`).
- Test with `curl -v` and `curl -b "session_id=hello123"`.

### [ ] Task 7.3: Custom headers & redirects
- Add `GET /set-headers` → set `X-App-Version` and `Cache-Control: no-store`.
- Add `GET /old-path` → call `http.Redirect(w, r, "/healthz", http.StatusMovedPermanently)`.
- Verify `301` and `Location` header with `curl -i`.

---

## Group 8 — Forms, Multipart Uploads & Streaming (`http.Flusher`)

### [ ] Task 8.1: Form URL-encoded endpoint (`POST /login`)
- Call `r.ParseForm()`, read `r.PostFormValue("username")` and `r.PostFormValue("password")`.
- Test with `curl -X POST http://127.0.0.1:8080/login -d "username=alice&password=secret"`.

### [ ] Task 8.2: Single file upload + MIME sniffing (`POST /upload`)
- Limit body size with `http.MaxBytesReader(w, r.Body, 10<<20)` (10 MB).
- Call `r.ParseMultipartForm(10 << 20)` and `file, header, err := r.FormFile("file")`.
- Read first 512 bytes and call `http.DetectContentType(buf)` to verify real file type (never trust `header.Header.Get("Content-Type")`!).
- Return `{filename, size, detected_content_type}`.

### [ ] Task 8.3: Multiple files + mixed form (`POST /upload-multiple`, `POST /profile`)
- Use `r.MultipartForm.File["files"]` for multiple files.
- Test with `curl -F "files=@a.txt" -F "files=@b.txt"`.

### [ ] Task 8.4: Server-Sent Events (SSE) streaming with `http.Flusher`
- Add `GET /events`:
  - Set `Content-Type: text/event-stream`, `Cache-Control: no-cache`, `Connection: keep-alive`.
  - Use `rc := http.NewResponseController(w)` (or `w.(http.Flusher)`) to flush a timestamp event every 1 second for 5 ticks—and **stop immediately** when `<-r.Context().Done()` fires!
  - Test with `curl -N http://127.0.0.1:8080/events` and press `Ctrl+C` early to confirm server stops ticking.

---

## Group 9 — Context Keys, Dependency Injection & Auth Middleware

### [ ] Task 9.1: Create typed context keys (zero key-collision)
- Create `src/internal/middleware/context.go`:
  - Define unexported `type contextKey string` and constants (`requestIDKey`, `authUserKey`).
  - Export typed helpers: `WithRequestID`, `RequestIDFromContext`, `WithAuthRole`, `AuthRoleFromContext`.

### [ ] Task 9.2: Create middleware chaining helper
- Create `src/internal/middleware/chain.go`:
  - `type Middleware func(http.Handler) http.Handler`
  - `func Chain(h http.Handler, mws ...Middleware) http.Handler` (apply in reverse order so `Chain(h, A, B)` runs `A -> B -> h`).

### [ ] Task 9.3: API Key Auth Middleware
- Create `src/internal/middleware/auth.go`:
  - `RequireAPIKey(validKey string) Middleware`: read `X-API-Key`; if missing/invalid return `401 Unauthorized` (use `subtle.ConstantTimeCompare` to prevent timing attacks!).
  - Attach role/identity into `r.Context()` and pass to `next.ServeHTTP`.

### [ ] Task 9.4: Role / Admin Guard Middleware
- Add `RequireAdmin() Middleware`: read role from `r.Context()`, if not `"admin"` return `403 Forbidden`.
- Protect `/api/v1/admin/stats` with `Chain(handler, RequireAPIKey(...), RequireAdmin())`.
- Verify `401` (no key), `403` (non-admin), and `200` (admin).

---

## Group 10 — Senior Error Handling & Panic Recovery

### [ ] Task 10.1: Define unified JSON error envelope
- In `src/internal/handler/errors.go`, define:
  ```json
  {
    "error": {
      "code": "NOT_FOUND",
      "message": "item not found",
      "request_id": "..."
    }
  }
  ```

### [ ] Task 10.2: Map PostgreSQL & domain errors cleanly
- Handle `repository.ErrNotFound` → `404`.
- Check PostgreSQL unique violations with `var pgErr *pgconn.PgError; errors.As(err, &pgErr)` and `pgErr.Code == "23505"` → `409 Conflict` (e.g., duplicate email on `POST /users`).
- Unexpected DB errors → log full internal error with `slog` + `request_id`, return generic `500` to client (never leak SQL strings!).

### [ ] Task 10.3: Build Panic Recovery Middleware
- Create `src/internal/middleware/recover.go`:
  - `defer func()` catching `recover()`, logging `debug.Stack()` + `request_id` with `slog.Error`, and returning `500` JSON (unless headers were already written).
  - Test with a `/debug/panic` route in dev mode and confirm the server stays alive and subsequent `/healthz` still returns `200`.

---

## Group 11 — Production Middleware Pipeline

### [ ] Task 11.1: Request ID Middleware (`src/internal/middleware/request_id.go`)
- Read `X-Request-Id` from request or generate a random hex/UUID ID.
- Store in `r.Context()` AND write `X-Request-Id` to response header.

### [ ] Task 11.2: Structured Access Log Middleware (`log/slog`)
- Wrap `w` with `statusResponseWriter` from Task 6.3.
- Log `method`, `path`, `status`, `bytes`, `duration_ms`, `request_id`, `remote_addr` after `next.ServeHTTP` returns.

### [ ] Task 11.3: CORS Middleware (`src/internal/middleware/cors.go`)
- Set `Access-Control-Allow-Origin`, `Access-Control-Allow-Methods`, `Access-Control-Allow-Headers`.
- Handle `OPTIONS` preflight with `204 No Content`.

### [ ] Task 11.4: Per-Request Timeout Middleware (`src/internal/middleware/timeout.go`)
- Wrap `r.Context()` with `context.WithTimeout(r.Context(), 5*time.Second)` + `defer cancel()`.
- Pass updated `r.WithContext(ctx)` downstream so slow DB queries auto-abort.

### [ ] Task 11.5: Per-IP Rate Limiter Middleware (`golang.org/x/time/rate`)
- Install inside `src/`: `cd src && go get golang.org/x/time/rate`.
- Protect a map of per-IP limiters with `sync.Mutex` (plus periodic cleanup of stale entries so memory doesn't leak!).
- Exceed rate limit in `curl` loop and verify `429 Too Many Requests` + `Retry-After` header.

---

## Group 12 — Concurrency, Worker Pool & Context Cancellation

### [ ] Task 12.1: Build a bounded background `WorkerPool` (`src/internal/worker/pool.go`)
- Avoid unbounded `go func()` in HTTP handlers!
- Create `Pool` with:
  - `jobs chan Job` (buffered channel, e.g., size 100)
  - `workers int` (e.g., 4)
  - `sync.WaitGroup`
- `Start(ctx)`: spawn `N` worker goroutines ranging over `jobs`.
- `Enqueue(job) error`: non-blocking `select` that drops/errors with `ErrQueueFull` if buffer is full (backpressure!).
- `Shutdown()`: `close(jobs)` and `wg.Wait()`.

### [ ] Task 12.2: Enqueue post-commit audit/email job
- On `POST /items` success, enqueue an audit/notification job into `WorkerPool`.
- Verify `POST /items` responds immediately (`<5ms`) while worker logs job completion 500ms later.

### [ ] Task 12.3: Test DB cancellation when client disconnects
- Add `GET /slow-query` running `SELECT pg_sleep(5)` using `r.Context()`.
- Run `curl --max-time 1 http://127.0.0.1:8080/slow-query` and verify server logs `context canceled` immediately instead of waiting 5 seconds.

---

## Group 13 — Graceful Shutdown & Server Lifecycle

### [ ] Task 13.1: Upgrade `src/cmd/api/main.go` with graceful shutdown
- Use `signal.NotifyContext(context.Background(), syscall.SIGINT, syscall.SIGTERM)`.
- Start `srv.ListenAndServe()` in a goroutine (check `errors.Is(err, http.ErrServerClosed)`).
- Block on `<-ctx.Done()`.
- Run ordered shutdown:
  1. `shutdownCtx, cancel := context.WithTimeout(context.Background(), 10*time.Second)`
  2. `srv.Shutdown(shutdownCtx)` *(stops new connections, finishes in-flight requests)*
  3. `workerPool.Shutdown()` *(drains queued background jobs)*
  4. `pool.Close()` *(closes Postgres connections cleanly)*

### [ ] Task 13.2: Verify zero-drop graceful shutdown manually
- Start a slow 3-second request (`curl http://127.0.0.1:8080/slow-ok`) and press `Ctrl+C` on the server after 1 second.
- Confirm the in-flight request completes with `200 OK` AND background jobs finish before the process exits.

---

## Group 14 — Clean Architecture & Hardened Outbound `http.Client`

### [ ] Task 14.1: Introduce `src/internal/service/item_service.go`
- Define small consumer-side interfaces (`ItemStore` / `AuditEnqueuer`).
- Move all business validation & orchestration out of `ItemHandler` into `ItemService`.
- Verify `src/internal/service/` has **zero** imports of `net/http` or `pgx`.

### [ ] Task 14.2: Route grouping `/api/v1` with `http.ServeMux`
- Create a sub-mux `apiV1 := http.NewServeMux()` for v1 endpoints and mount it onto root mux using `http.StripPrefix("/api/v1", apiV1)`.
- Mount `/api/v1/admin/` with auth + admin middleware.

### [ ] Task 14.3: Build a hardened outbound `http.Client` (`src/internal/client/webhook_client.go`)
- Never use `http.DefaultClient` (it has **no timeout**!).
- Configure `&http.Client{Timeout: 5 * time.Second, Transport: &http.Transport{MaxIdleConns: 100, MaxIdleConnsPerHost: 10, IdleConnTimeout: 90 * time.Second}}`.
- Implement `Send(ctx context.Context, url string, payload []byte) error` using `http.NewRequestWithContext`, always `defer resp.Body.Close()`, drain/limit body with `io.LimitReader`, and retry `5xx`/network errors with exponential backoff + jitter (respecting `ctx.Done()`!).

---

## Group 15 — Automated Senior-Level Testing (`-race`, `httptest`, Postgres)

### [ ] Task 15.1: Table-driven unit tests for `ItemService`
- Create `src/internal/service/item_service_test.go`.
- Use an in-memory mock implementing `ItemStore` interface.
- Test valid creation, negative price, empty name, not found, and queue-full handling.

### [ ] Task 15.2: Handler unit tests with `httptest.NewRecorder()`
- Create `src/internal/handler/item_handler_test.go`.
- Test status codes (`201`, `400`, `404`, `422`), JSON body shape, and invalid IDs without opening a real TCP port.

### [ ] Task 15.3: Middleware & full router tests with `httptest.NewServer()`
- Test full middleware chain (Request ID, Auth `401`/`403`, Rate Limit `429`, Panic Recovery `500`) over real HTTP calls using `httptest.NewServer`.

### [ ] Task 15.4: Real PostgreSQL integration test
- Create `src/internal/repository/item_repo_test.go` (guarded with `testing.Short()` or `TEST_DATABASE_URL`).
- Test `Create` → `GetByID` → `Patch` → `Delete` against real Docker Postgres (`go_db`).

### [ ] Task 15.5: Run full test suite with race detector
- Run from `src/` (or `make test` from root):
  ```bash
  cd src && go test -race -cover ./...
  ```
- Verify 0 data races and all tests pass.

---

## Group 16 — SQL Transactions (`FOR UPDATE`), `pprof` & Docker Build

### [ ] Task 16.1: Create `src/migrations/003_create_orders.sql`
- Add `stock INT NOT NULL DEFAULT 0 CHECK (stock >= 0)` to `items` (or create `products` + `orders` tables).
- Apply migration to Postgres (`docker exec -i postgres psql -U postgres -d go_db < src/migrations/003_create_orders.sql`).

### [ ] Task 16.2: Implement transactional purchase (`CreateOrder`)
- In `src/internal/repository/`:
  1. `tx, err := pool.BeginTx(ctx, pgx.TxOptions{})`
  2. `defer tx.Rollback(ctx)` *(safe no-op after `Commit`)*
  3. Lock row: `SELECT stock, price FROM items WHERE id = $1 FOR UPDATE`
  4. Return `ErrOutOfStock` if `stock < qty`
  5. `UPDATE items SET stock = stock - $1 WHERE id = $2`
  6. `INSERT INTO orders ...`
  7. `return tx.Commit(ctx)`

### [ ] Task 16.3: Write a concurrency race test for overselling
- In a test, seed 1 item with `stock = 5`.
- Launch 20 concurrent goroutines each trying to buy `1` unit at the same time.
- Assert **exactly 5 succeed** and **15 fail with out-of-stock**, and final DB `stock == 0` (never negative!).

### [ ] Task 16.4: Add `net/http/pprof` on an internal-only admin server
- **Never** mount `pprof` on the public router!
- Spin up a second `http.Server` bound only to `127.0.0.1:6060` using `net/http/pprof` handlers (`http.DefaultServeMux` or dedicated `pprofMux`).
- Run `go tool pprof http://127.0.0.1:6060/debug/pprof/goroutine` while server runs.

### [ ] Task 16.5: Multi-stage `Dockerfile` (in project root) + full Compose run
- Create `./Dockerfile`:
  - Stage 1 (`golang:1.27-alpine` or matching Go version): set `WORKDIR /src`, copy `src/go.mod src/go.sum`, `go mod download`, copy `src/`, run `CGO_ENABLED=0 go build -o /app/api ./cmd/api`.
  - Stage 2 (`gcr.io/distroless/static-debian12` or `alpine:3.20`): copy `/app/api`, run as non-root user.
- Add `api` service to `docker-compose.yml` (`depends_on: postgres: condition: service_healthy`) and verify `docker compose up --build`.

---

## Group 17 — Senior Capstone (Build One End-to-End Manually)

Once Groups 0–16 are checked off, combine everything into one portfolio-ready repository:

- **Option A — Multi-Tenant Webhook & Event Delivery Engine**
  - Tables: `tenants`, `webhook_endpoints`, `events`, `delivery_attempts`
  - Features: API key auth, HMAC-SHA256 payload signatures, bounded worker pool, exponential backoff retries, dead-letter status, idempotency keys, `pprof`, `-race` concurrency tests.
- **Option B — Flash-Sale Inventory & Order Reservation API**
  - Tables: `users`, `products`, `reservations`, `orders`
  - Features: `SELECT ... FOR UPDATE` transactions, background expiration worker releasing unclaimed reservations, rate limiting, concurrency stress tests.

---

## Cheat Sheet — Senior Go Verification Commands

```bash
# Run server (from project root via Makefile, or cd src)
make run
# or: cd src && go run ./cmd/api

# Run tests with race detector & coverage
make test
# or: cd src && go test -race -v -cover ./...

# Vet & static checks
cd src && go vet ./...

# Check HTTP headers & status codes
curl -i http://127.0.0.1:8080/healthz
curl -v -X POST http://127.0.0.1:8080/api/v1/items \
  -H "Content-Type: application/json" \
  -H "X-API-Key: dev-secret-key" \
  -d '{"name":"Keyboard","price":149.99}'

# Inspect Postgres directly
docker exec -it postgres psql -U postgres -d go_db

# Inspect live goroutines via pprof
curl http://127.0.0.1:6060/debug/pprof/goroutine?debug=1
```

---

## The Golden Pattern (`net/http` + DI + Context + JSON)

Every senior Go `net/http` handler follows this clean, dependency-injected pattern:

```go
type ItemHandler struct {
	svc ItemService
	log *slog.Logger
}

func (h *ItemHandler) GetByID(w http.ResponseWriter, r *http.Request) {
	id, err := strconv.ParseInt(r.PathValue("id"), 10, 64)
	if err != nil || id <= 0 {
		writeError(w, r, http.StatusBadRequest, "INVALID_ID", "id must be a positive integer")
		return
	}

	item, err := h.svc.GetByID(r.Context(), id)
	if err != nil {
		if errors.Is(err, repository.ErrNotFound) {
			writeError(w, r, http.StatusNotFound, "NOT_FOUND", "item not found")
			return
		}
		h.log.ErrorContext(r.Context(), "get item failed", "error", err, "id", id)
		writeError(w, r, http.StatusInternalServerError, "INTERNAL_ERROR", "internal server error")
		return
	}

	writeJSON(w, http.StatusOK, item)
}
```
