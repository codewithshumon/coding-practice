# Universal App-Building Learning Lab — Mini-Step Structure Template

> **Purpose:** A reusable blueprint for generating a **strictly mini-step**, hands-on, manual, database-backed `TASK_LIST.md` for **any language, framework, or backend stack**.
>
> **Core Philosophy:**
> 1. **Mini-steps only (never dump everything together)** — each task does **one** small, concrete thing (5–15 minutes). Never bundle multiple files, 5 CRUD routes, or setup + testing into a single task.
> 2. **Manual coding only** — the checklist guides *what* to build and *how* to test it; you write all the code yourself.
> 3. **Real database from Day 1** — no fake in-memory maps/dicts; spin up a real DB in Docker in Group 0.
> 4. **Verify every increment** — every feature/group ends with exact `curl`, DB CLI, or automated test checks (both happy path and error path).

---

## Stack Configuration (Fill Before Generating a Task List)

| Placeholder | Example (Go `net/http` Senior) | Example (FastAPI) |
|---|---|---|
| `{{LANGUAGE}}` | Go (1.22+) | Python 3.12 |
| `{{FRAMEWORK}}` | `net/http` (stdlib) / `Echo` / `Gin` | `FastAPI` |
| `{{DATABASE}}` | PostgreSQL 16 (`pgx/v5`) | PostgreSQL 16 (`SQLAlchemy`) |
| `{{MIGRATION_TOOL}}` | `psql` SQL files / `goose` / `golang-migrate` | `alembic` |
| `{{VALIDATION_LIB}}` | stdlib custom / `go-playground/validator` | `Pydantic` |
| `{{CONFIG_LIB}}` | `godotenv` / `caarlos0/env` | `pydantic-settings` |
| `{{LOG_LIB}}` | `log/slog` (stdlib) | `structlog` / `logging` |
| `{{TEST_TOOLS}}` | `testing`, `httptest`, `-race` | `pytest`, `httpx` |
| `{{PROJECT_NAME}}` | `go-nethttp-senior` | `fastapi-learn` |
| `{{PORT}}` | `8080` | `4000` |
| `{{INCLUDE_SENIOR_GROUPS}}` | `true` | `false` |

---

## Strict Mini-Step Rules (Apply to Every Generated `TASK_LIST.md`)

1. **One atomic action per task:**
   - **BAD (too big):** *"Implement Repository + all 6 CRUD endpoints + test with curl."*
   - **GOOD (mini-steps):** Separate tasks for (a) SQL migration, (b) apply & inspect DB table, (c) model/DTO structs, (d) JSON helper, (e) Repo `Create`, (f) Repo `List` & `GetByID`, (g) Repo `Update`/`Patch`/`Delete`, (h) Handler `Create`/`List`, (i) Handler `Get`/`Update`/`Patch`/`Delete`, (j) route registration, (k) `curl` + DB verification.
2. **Exact anatomy for every task:**
   - **Header:** `### [ ] Task X.Y: <Single concrete action>`
   - **Target:** Exact file path(s) and symbol names (struct, function, interface, route).
   - **What to write:** Concise bullet points explaining *what* it must do and *why* (no full copy-paste solution dump, except one short Golden Pattern at the very end).
   - **Verify:** Exact command (`curl -i`, `psql`, `docker compose ps`, `go test`) with expected status code / output when possible.
3. **Idiomatic to the target language/framework:**
   - Use the target stack's native patterns (e.g., Go `net/http` `/{$}`, `r.PathValue`, `http.MaxBytesReader`, `Unwrap()`; FastAPI `Depends()`, `BaseModel`; Rust Axum `State`, `Extractor`).

---

## Mini-Step Template Structure

### Header
```markdown
# {{FRAMEWORK}} Learning Lab — Mini-Step Task Checklist ({{DATABASE}} Edition)

> **How to use:** Work through **one mini-task at a time**, in exact order.
> Each mini-task tells you **what file to create/edit**, **what code/behavior to write**, and **how to verify it**.
> Mark `[x]` **only after** you write the code manually and see the verification pass.
>
> **Rule:** No fake in-memory storage. Everything runs against a real {{DATABASE}} instance in Docker.
```

---

### Group 0 — Project Setup + Docker + PostgreSQL + Config *(11–13 mini-steps)*
- **Task 0.1:** Create project folder (`{{PROJECT_NAME}}`) and initialize module/toolchain (`go mod init`, `venv`, `npm init`, `cargo init`).
- **Task 0.2:** Create `.gitignore`.
- **Task 0.3:** Create `docker-compose.yml` (Database with healthcheck + persistent volume).
- **Task 0.4:** Start containers (`docker compose up -d`) and verify `(healthy)` via `docker compose ps`.
- **Task 0.5:** Verify direct DB CLI access (`psql` `SELECT 1;`).
- **Task 0.6:** Create `.env` (local) and `.env.example` (committed).
- **Task 0.7:** Create idiomatic project folders (`cmd/`, `internal/config/`, `internal/db/`, `internal/model/`, `internal/repository/`, `internal/service/`, `internal/handler/`, `internal/middleware/`, `migrations/`).
- **Task 0.8:** Install core dependencies (framework, DB driver/pool, env/config loader).
- **Task 0.9:** Create typed config loader (`config`) and fail fast on missing required vars.
- **Task 0.10:** Create DB connection pool (`db`) with pool limits (`MaxConns`, `MinConns`, lifetimes) + startup `Ping`.
- **Task 0.11:** Create minimal entrypoint (`main`) that loads config, pings DB, logs `"Database connected"`, and exits cleanly.
- **Task 0.12:** Create `Makefile` / task runner (`run`, `test`, `db-up`, `db-down`, `psql`).

---

### Group 1 — First Route & Server Lifecycle *(4 mini-steps)*
- **Task 1.1:** Create `health` handler (`GET /` hello + `GET /healthz` pinging DB and returning `200` or `503`).
- **Task 1.2:** Wire router + explicit HTTP server timeouts (`ReadHeaderTimeout`, `ReadTimeout`, `WriteTimeout`, `IdleTimeout`) in `main`.
- **Task 1.3:** Run server and test happy + 404 + 405 paths with `curl -i`.
- **Task 1.4:** Stop DB container temporarily and verify `GET /healthz` returns `503`, then restart DB.

---

### Group 2 — Schema, JSON Helpers & Full CRUD *(10–11 mini-steps)*
- **Task 2.1:** Create SQL migration `001_create_items.sql` and apply it; verify with `\d items`.
- **Task 2.2:** Create strict JSON read/write helpers (body size limit, reject unknown fields, reject trailing data, set `Content-Type` before status code).
- **Task 2.3:** Create `Item` domain model and request DTOs (`Create`, `Update` for PUT, `Patch` with optional/nullable fields for PATCH).
- **Task 2.4:** Create `ItemRepository` struct + `ErrNotFound` + `Create` method.
- **Task 2.5:** Add `List` and `GetByID` methods to `ItemRepository`.
- **Task 2.6:** Add `Update` (`PUT`), `Patch` (`PATCH`), and `Delete` methods to `ItemRepository`.
- **Task 2.7:** Create `ItemHandler` with `Create` (`201`) and `List` (`200`, empty array `[]` not `null`).
- **Task 2.8:** Add `GetByID` (`200`/`404`), `Update` (`200`/`404`), `Patch` (`200`/`404`), and `Delete` (`204`/`404`) handlers.
- **Task 2.9:** Register all CRUD routes in router.
- **Task 2.10:** Test every CRUD endpoint manually with `curl` and inspect rows in DB via `psql`.

---

### Group 3 — Path Parameters & Routing Edge Cases *(5 mini-steps)*
- **Task 3.1:** Integer/UUID path param (`GET /users/{id}`) + string path param (`GET /users/{username}/profile`); test invalid ID → `400`/`422`.
- **Task 3.2:** Multiple path params (`GET /orgs/{org}/repos/{repo}`).
- **Task 3.3:** Wildcard / multi-segment path param (`GET /files/{path...}`).
- **Task 3.4:** Constrained enum path param (`GET /catalog/{category}` allowing only `books|movies|music`).
- **Task 3.5:** Test router precedence, `HEAD` handling, and `405 Method Not Allowed` + `Allow` header with `curl -i`.

---

### Group 4 — Query Parameters & Dynamic DB Filtering *(4–5 mini-steps)*
- **Task 4.1:** Required + default query params (`GET /search?q=...&page=1`); missing `q` → `400`/`422`.
- **Task 4.2:** Validated pagination (`page` / `limit` with `1 <= limit <= 100`) backed by SQL `LIMIT` + `OFFSET`.
- **Task 4.3:** Dynamic DB filtering (`GET /items/filter?name=...&max_price=...&in_stock=...`) using parameterized SQL (zero SQL injection).
- **Task 4.4:** Multi-value list query param (`GET /items/by-ids?ids=1&ids=3`) using `ANY($1)` / `IN (...)`.

---

### Group 5 — Strict Request Decoding, Nested Structs & Validation *(3–4 mini-steps)*
- **Task 5.1:** Create `002_create_users.sql` migration (`id`, `username` UNIQUE, `email` UNIQUE, `password_hash`, `role`, `created_at`) and apply it.
- **Task 5.2:** Define nested request payload (`Address` inside `RegisterUserRequest` + `tags` list) and field-level validation helper returning `422`.
- **Task 5.3:** Test strict decoder rejection with `curl`: unknown fields, trailing JSON garbage, empty body, oversized payload (`413`), invalid fields (`422`).

---

### Group 6 — Response DTOs & Writer Internals *(3 mini-steps)*
- **Task 6.1:** Separate DB model from `UserResponse` DTO + hash passwords (`bcrypt`/`argon2`); verify `password_hash` is in DB but never in JSON response.
- **Task 6.2:** Compare optional/nullable field serialization (`omitempty` vs pointer/nullable types).
- **Task 6.3:** Build a response-writer wrapper capturing `StatusCode` & `BytesWritten` (preserving underlying streaming/flushing interfaces).

---

### Group 7 — Headers, Cookies & Redirects *(3 mini-steps)*
- **Task 7.1:** Read standard (`User-Agent`) & custom (`X-Request-Id`) request headers (`GET /whoami`).
- **Task 7.2:** Set `HttpOnly`/`SameSite` cookies (`GET /set-cookie`) and read cookies (`GET /read-cookie`); verify with `curl -v` & `curl -b`.
- **Task 7.3:** Set custom response headers (`GET /set-headers`) and `301`/`302` redirect (`GET /old-path`).

---

### Group 8 — Forms, Multipart Uploads & Streaming *(4 mini-steps)*
- **Task 8.1:** URL-encoded form handling (`POST /login`).
- **Task 8.2:** Single file upload (`POST /upload`) with max-size enforcement + magic-byte content-type detection.
- **Task 8.3:** Multiple file uploads (`POST /upload-multiple`) and mixed form + file (`POST /profile`).
- **Task 8.4:** Streaming / Server-Sent Events (`GET /events`) flushing chunks and stopping immediately on client disconnect.

---

### Group 9 — Context, Dependency Injection & Auth Guards *(4 mini-steps)*
- **Task 9.1:** Typed private context keys (preventing key collisions) + getters/setters (`RequestID`, `AuthRole`).
- **Task 9.2:** Middleware chaining helper (`Chain(handler, mw1, mw2...)`).
- **Task 9.3:** Constant-time API key (or JWT) auth middleware returning `401`.
- **Task 9.4:** Role/Admin guard middleware returning `403`; test `401`, `403`, and `200`.

---

### Group 10 — Error Handling & Panic Recovery *(3 mini-steps)*
- **Task 10.1:** Unified JSON error envelope (`{"error":{"code","message","request_id"}}`).
- **Task 10.2:** Map DB & domain errors cleanly (`ErrNotFound` → `404`, DB unique violation → `409 Conflict`, unexpected error → logged internally + generic `500`).
- **Task 10.3:** Panic/exception recovery middleware logging stack trace + returning `500` without crashing server.

---

### Group 11 — Production Middleware Pipeline *(5 mini-steps)*
- **Task 11.1:** Request ID middleware (read or generate ID, attach to context + response header).
- **Task 11.2:** Structured access-log middleware (`method`, `path`, `status`, `bytes`, `duration_ms`, `request_id`).
- **Task 11.3:** CORS middleware handling `OPTIONS` preflight (`204`).
- **Task 11.4:** Per-request timeout middleware wrapping `context.WithTimeout`.
- **Task 11.5:** Per-IP rate limiter middleware returning `429 Too Many Requests` + `Retry-After`.

---

### Group 12 — Concurrency, Worker Pool & Request Cancellation *(3 mini-steps)*
- **Task 12.1:** Build a bounded background `WorkerPool` (buffered queue, fixed workers, backpressure when full, `WaitGroup` drain).
- **Task 12.2:** Enqueue post-commit audit/email job on resource creation; verify instant API response + delayed worker log.
- **Task 12.3:** Test DB query cancellation (`pg_sleep(5)`) when client aborts (`curl --max-time 1`).

---

### Group 13 — Graceful Shutdown & Server Lifecycle *(2 mini-steps)*
- **Task 13.1:** Trap `SIGINT`/`SIGTERM`, run ordered shutdown: `server.Shutdown` → `workerPool.Shutdown` → `dbPool.Close`.
- **Task 13.2:** Verify zero-drop shutdown manually by sending a 3s request and interrupting server mid-flight.

---

### Group 14 — Clean Architecture & Hardened Outbound HTTP Client *(3 mini-steps)*
- **Task 14.1:** Extract `Service` layer with consumer-side repository interfaces (zero HTTP or DB driver imports in `service/`).
- **Task 14.2:** Group versioned routes under `/api/v1` and `/api/v1/admin` with route-group middleware.
- **Task 14.3:** Build hardened outbound HTTP client (explicit timeout, connection pool transport, body limit, retry with exponential backoff + context cancellation).

---

### Group 15 — Automated Senior-Level Testing *(5 mini-steps)* *(when `{{INCLUDE_SENIOR_GROUPS}} = true`)*
- **Task 15.1:** Table-driven unit tests for service layer with fake/mock repository.
- **Task 15.2:** In-process HTTP handler tests (`httptest.NewRecorder` / `TestClient`).
- **Task 15.3:** Full middleware & router integration tests (`httptest.NewServer`).
- **Task 15.4:** Real Docker PostgreSQL repository integration tests.
- **Task 15.5:** Run full suite with race detector & coverage (`go test -race -cover ./...`).

---

### Group 16 — SQL Transactions (`FOR UPDATE`), Profiling & Docker *(5 mini-steps)* *(when `{{INCLUDE_SENIOR_GROUPS}} = true`)*
- **Task 16.1:** Add `stock` / `orders` schema migration (`CHECK (stock >= 0)`).
- **Task 16.2:** Implement transactional purchase/reservation (`BeginTx` → `defer Rollback` → `SELECT ... FOR UPDATE` → `UPDATE` → `INSERT` → `Commit`).
- **Task 16.3:** Write a 20-goroutine parallel concurrency test verifying zero overselling.
- **Task 16.4:** Expose profiling/metrics (`pprof` / Prometheus) on an **internal-only** port (`127.0.0.1:6060`), never public.
- **Task 16.5:** Multi-stage `Dockerfile` (non-root minimal image) + `docker compose up --build` full-stack verification.

---

### Group 17 — Senior Capstone: Build One Real App End-to-End
- **Option A — Multi-Tenant Webhook & Event Delivery Engine:** Tenants, endpoints, events, delivery attempts, HMAC-SHA256 signing, worker pool + exponential backoff retries, idempotency keys, `-race` tests.
- **Option B — Flash-Sale Inventory & Order Reservation API:** Users, products, reservations, orders, `SELECT ... FOR UPDATE` transactions, expiration worker, rate limiting, concurrency stress tests.
- **Option C — Rate-Limited URL Shortener & Analytics Service:** Short links, Redis/DB caching, async click-event worker pool, structured logs, metrics.

---

## Cheat Sheet & The Golden Pattern (Mandatory Ending Sections)

Every generated `TASK_LIST.md` MUST end with:
1. **Cheat Sheet — Verification Commands:** Ready-to-copy `curl`, test/race, linter, and Docker/`psql` commands.
2. **The Golden Pattern:** One 20–30 line canonical handler snippet showing the stack's idiomatic flow:
   `Parse & Validate Input → Call Service with Context → Map Domain Errors → Write JSON Response`.

---

## Prompt to Generate a New Mini-Step `TASK_LIST.md`

> *"Using `LEARNING_LAB_TEMPLATE.md` and `TASK_LIST_TEMPLATE.md`, generate a strict mini-step `TASK_LIST.md` for **{{LANGUAGE}}** + **{{FRAMEWORK}}** + **{{DATABASE}}** (`{{INCLUDE_SENIOR_GROUPS}}`). Keep every task atomic (one small file, method, or test per task — never bundle multiple features together), include exact file paths, symbol names, `curl`/DB/`test` verification commands, and end with the Cheat Sheet and Golden Pattern. Do not write the application source code."*
