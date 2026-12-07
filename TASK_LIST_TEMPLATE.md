# Universal App-Building Task List Template (Mini-Step Pattern — Any Language / Framework)

> **Purpose of this file:** A reusable, **strictly mini-step** blueprint modeled on the `TASK_LIST.md` pattern.
> Use it to generate a step-by-step, manual build checklist for **any backend language or framework**
> (e.g., Go + `net/http`, Go + Echo/Gin, Rust + Axum, TypeScript + NestJS, Python + FastAPI, Java + Spring Boot).
>
> **How to use it:**
> 1. Fill in the **Stack Blueprint** table below (or prompt an assistant using the bottom prompt).
> 2. Replace every `{{PLACEHOLDER}}` with concrete, idiomatic tools, packages, file paths, and commands for that stack.
> 3. Work through **one mini-task at a time** manually — write the code yourself, verify with `curl` / `psql` / tests, and only then check `[x]`.

---

## Stack Blueprint (Fill This In First)

| Slot | Description | Example (Go `net/http` Senior) | Example (FastAPI) |
| :--- | :--- | :--- | :--- |
| `{{LANGUAGE}}` | Target language & version | Go 1.22+ | Python 3.12 |
| `{{FRAMEWORK}}` | Web router / framework | `net/http` (stdlib) / `Echo` / `Gin` | `FastAPI` |
| `{{DB_ENGINE}}` | Primary database | PostgreSQL 16 (Docker) | PostgreSQL 16 (Docker) |
| `{{DB_LAYER}}` | Driver / query builder / ORM | `pgx/v5` + `sqlc` | `SQLAlchemy` + `psycopg2` |
| `{{MIGRATION_TOOL}}` | Schema migration tool | `goose` / `golang-migrate` / SQL | `alembic` |
| `{{VALIDATION_LIB}}` | Input & schema validation | Custom / `go-playground/validator` | `Pydantic` |
| `{{CONFIG_LIB}}` | Env & config loader | `godotenv` / `caarlos0/env` | `pydantic-settings` |
| `{{LOG_LIB}}` | Structured logger | `log/slog` (stdlib) | `structlog` / `logging` |
| `{{TEST_TOOLS}}` | Testing & HTTP test tools | `testing`, `httptest`, `-race` | `pytest`, `httpx` |
| `{{PROJECT_NAME}}` | Folder & module name | `go-nethttp-senior` | `fastapi-learn` |
| `{{PORT}}` | Local server port | `8080` | `4000` |
| `{{INCLUDE_SENIOR_TRACK}}` | Include Groups 15–16 (testing, tx, prod) | `true` | `false` |

---

## Mandatory Mini-Step Rules (Apply to Every Task Generated)

1. **One atomic mini-step per task (NEVER bundle):**
   - Never combine migration + models + all CRUD handlers + tests into one task.
   - Split setup into individual steps (`mkdir/init` → `.gitignore` → `docker-compose.yml` → `up/ps` → `psql` check → `.env` → folders → deps → config → DB pool → ping smoke test → `Makefile`).
   - Split CRUD into individual steps (migration → apply/verify → JSON helper → DTOs → Repo `Create` → Repo `List`/`GetByID` → Repo `Update`/`Patch`/`Delete` → Handler `Create`/`List` → Handler `Get`/`Update`/`Patch`/`Delete` → register routes → `curl` + DB inspect).
2. **Concrete file paths & symbol names:** State the exact file path and exact struct, class, function, interface, or route names.
3. **Real database from Group 0:** No fake in-memory maps/dicts; spin up `{{DB_ENGINE}}` in Docker Compose.
4. **Testable outcome:** Include exact `curl`, SQL, or test commands (both happy path and error path, e.g., `201` vs `400`/`404`/`422`).
5. **Idiomatic to the target stack:** Use the language's native patterns (`context.Context`, interfaces, explicit errors in Go; async/Pydantic/Depends in FastAPI; Extractors/State in Rust).

---

# Template: `{{PROJECT_NAME}}` — Mini-Step Task Checklist (`{{LANGUAGE}}` / `{{FRAMEWORK}}`)

> **How to use:** Work through **one mini-task at a time** in exact order. Mark `[x]` only after writing the code manually and seeing the verification pass.

---

## Group 0 — Project Setup + Docker + Database + Config

- [ ] **Task 0.1: Create project folder & initialize module/toolchain**
  - Action: `mkdir -p {{PROJECT_NAME}} && cd {{PROJECT_NAME}}` + init (`go mod init`, `uv init`, `npm init`, etc.) + verify manifest file exists.
- [ ] **Task 0.2: Create `.gitignore`**
  - Ignore binaries/build artifacts, `.env`, virtualenvs/dependencies, IDE folders.
- [ ] **Task 0.3: Create `docker-compose.yml`**
  - Define `{{DB_ENGINE}}` with healthcheck, port mapping, and named persistent volume.
- [ ] **Task 0.4: Start DB container & verify health**
  - Verify: `docker compose up -d && docker compose ps` shows `(healthy)`.
- [ ] **Task 0.5: Verify direct DB CLI connectivity**
  - Run `SELECT 1;` via `psql` (or DB client) inside container.
- [ ] **Task 0.6: Create `.env` and `.env.example`**
  - Include `HOST`, `PORT={{PORT}}`, `ENV`, `LOG_LEVEL`, `DATABASE_URL`, `API_KEY`.
- [ ] **Task 0.7: Create idiomatic project folders**
  - e.g., entrypoint (`cmd/api/`), `config`, `db`, `model`, `repository`, `service`, `handler`, `middleware`, `migrations`.
- [ ] **Task 0.8: Install core dependencies**
  - Install `{{FRAMEWORK}}`, `{{DB_LAYER}}`, `{{CONFIG_LIB}}`, `{{VALIDATION_LIB}}`.
- [ ] **Task 0.9: Create typed config loader (`config`)**
  - Load env vars into a strongly typed config struct/object; fail fast if required vars (`DATABASE_URL`) are missing.
- [ ] **Task 0.10: Create DB connection pool (`db`)**
  - Configure pool limits (`MaxConns`, `MinConns`, lifetimes) + startup `Ping()` check.
- [ ] **Task 0.11: Create minimal entrypoint (`main`) DB smoke test**
  - Load config, connect to DB, log `"Database connected"`, exit cleanly.
- [ ] **Task 0.12: Create `Makefile` (or task runner)**
  - Targets: `run`, `test`, `db-up`, `db-down`, `psql`.

---

## Group 1 — First Route & Server Lifecycle

- [ ] **Task 1.1: Create `health` handler**
  - `GET /` → `{"message": "Hello, World!"}`
  - `GET /healthz` → ping DB with short timeout; return `200` (`{"status":"ok"}`) or `503` if DB is unreachable.
- [ ] **Task 1.2: Wire router & explicit server timeouts in `main`**
  - Configure `ReadHeaderTimeout`, `ReadTimeout`, `WriteTimeout`, `IdleTimeout`; bind to `127.0.0.1:{{PORT}}`.
- [ ] **Task 1.3: Start server & test routes with `curl -i`**
  - Verify `GET /` (`200`), `GET /healthz` (`200`), unknown path (`404`), wrong method (`405`).
- [ ] **Task 1.4: Verify `503` unhealthy check**
  - Temporarily stop DB container, call `GET /healthz` → confirm `503`, restart DB.

---

## Group 2 — Schema, JSON Helpers & Full CRUD (Real DB)

- [ ] **Task 2.1: Create SQL migration `001_create_items.sql` & apply it**
  - Columns: `id`, `name`, `price`, `description` (nullable), `in_stock` (bool default true), `created_at`, `updated_at`.
  - Verify table schema directly in DB (`\d items`).
- [ ] **Task 2.2: Create strict JSON read/write helpers**
  - Enforce max request body size, reject unknown JSON fields, reject trailing JSON data, set `Content-Type` header before writing status code.
- [ ] **Task 2.3: Define Domain Model & Request/Response DTOs (`model/item`)**
  - `Item`, `CreateItemRequest`, `UpdateItemRequest` (PUT), `PatchItemRequest` (optional/pointer fields for PATCH).
- [ ] **Task 2.4: Implement Repository struct, `ErrNotFound`, and `Create`**
  - Parameterized `INSERT ... RETURNING ...`.
- [ ] **Task 2.5: Add `List` and `GetByID` to Repository**
  - Map missing-row error to `ErrNotFound`.
- [ ] **Task 2.6: Add `Update` (`PUT`), `Patch` (`PATCH`), and `Delete` to Repository**
  - `Patch` preserves omitted/nil fields; `Delete` checks affected row count and returns `ErrNotFound` when `0`.
- [ ] **Task 2.7: Implement Handler `Create` (`POST /items` → `201`) and `List` (`GET /items` → `200`)**
  - Empty list must return `[]`, not `null`.
- [ ] **Task 2.8: Implement Handler `GetByID` (`200`/`404`), `Update` (`200`/`404`), `Patch` (`200`/`404`), and `Delete` (`204`/`404`)**
- [ ] **Task 2.9: Register all CRUD routes in router**
- [ ] **Task 2.10: Test full CRUD with `curl` & verify rows in DB**

---

## Group 3 — Path Parameters & Routing Edge Cases

- [ ] **Task 3.1: Integer/UUID path param (`GET /users/{id}`) + string param (`GET /users/{username}/profile`)**
  - Verify `/users/abc` returns `400`/`422`.
- [ ] **Task 3.2: Multiple path params (`GET /orgs/{org}/repos/{repo}`)**
- [ ] **Task 3.3: Wildcard / multi-segment path param (`GET /files/{path...}`)**
- [ ] **Task 3.4: Constrained enum path param (`GET /catalog/{category}`)**
  - Allow only `books | movies | music`; reject others with `400`/`422`.
- [ ] **Task 3.5: Verify route precedence, `HEAD`, and `405 Method Not Allowed` + `Allow` header with `curl -i`**

---

## Group 4 — Query Parameters & Dynamic DB Filtering

- [ ] **Task 4.1: Required + default query params (`GET /search?q=...&page=1`)**
  - Missing `q` returns `400`/`422`.
- [ ] **Task 4.2: Validated pagination (`page` & `limit`, `1 <= limit <= 100`) backed by SQL `LIMIT`/`OFFSET`**
- [ ] **Task 4.3: Dynamic DB filtering (`GET /items/filter?name=...&max_price=...&in_stock=...`)**
  - Use parameterized SQL placeholders only (zero SQL injection).
- [ ] **Task 4.4: Multi-value list query param (`GET /items/by-ids?ids=1&ids=3`)**
  - Query DB with `ANY(...)` / `IN (...)`.

---

## Group 5 — Strict Request Decoding, Nested Payloads & Validation

- [ ] **Task 5.1: Create migration `002_create_users.sql` with unique constraints & apply it**
  - Columns: `id`, `username` (UNIQUE), `email` (UNIQUE), `password_hash`, `role`, `created_at`.
- [ ] **Task 5.2: Define nested request DTO (`Address` inside `RegisterUserRequest` + `tags` list) & field validator**
  - Return structured `422` field errors on invalid email, short password, or missing required fields.
- [ ] **Task 5.3: Test strict decoder edge cases with `curl`**
  - Verify rejection of unknown fields, trailing JSON garbage, empty body, and oversized payload (`413`).

---

## Group 6 — Response DTOs & Writer Internals

- [ ] **Task 6.1: Map DB `User` to `UserResponse` DTO + password hashing (`bcrypt`/`argon2`)**
  - Verify `password_hash` is stored in DB but never returned in HTTP JSON.
- [ ] **Task 6.2: Compare nullable/optional JSON field omission (`omitempty` / pointers)**
- [ ] **Task 6.3: Build response-writer wrapper capturing `StatusCode` & `BytesWritten`**
  - Preserve underlying flusher/streaming support (e.g., `Unwrap()` in Go).

---

## Group 7 — Headers, Cookies & Redirects

- [ ] **Task 7.1: Read request headers (`User-Agent`, `X-Request-Id`) on `GET /whoami`**
- [ ] **Task 7.2: Set secure cookies (`HttpOnly`, `SameSite`, `Secure`) on `GET /set-cookie` and read them on `GET /read-cookie`**
- [ ] **Task 7.3: Set custom response headers (`GET /set-headers`) and `301`/`302` redirect (`GET /old-path`)**
  - Verify with `curl -v` and `curl -b`.

---

## Group 8 — Forms, File Uploads & Streaming

- [ ] **Task 8.1: URL-encoded form handling (`POST /login`)**
- [ ] **Task 8.2: Single file upload (`POST /upload`) with max size check & magic-byte MIME detection**
- [ ] **Task 8.3: Multiple file uploads (`POST /upload-multiple`) & mixed form + file (`POST /profile`)**
  - Verify with `curl -F` and test oversized upload rejection (`413`).
- [ ] **Task 8.4: Streaming / Server-Sent Events (`GET /events`)**
  - Flush periodic chunks and stop immediately when client disconnects.

---

## Group 9 — Context, Dependency Injection & Auth Guards

- [ ] **Task 9.1: Create typed private context keys & helpers (`RequestID`, `AuthRole`)**
- [ ] **Task 9.2: Create middleware chaining helper (`Chain`)**
- [ ] **Task 9.3: Implement constant-time API Key (or JWT) auth middleware (`401 Unauthorized`)**
- [ ] **Task 9.4: Implement Role/Admin guard middleware (`403 Forbidden`)**
  - Verify `401` (missing/bad key), `403` (non-admin), `200` (admin).

---

## Group 10 — Error Handling & Panic Recovery

- [ ] **Task 10.1: Define unified JSON error envelope (`code`, `message`, `request_id`)**
- [ ] **Task 10.2: Map domain & DB errors (`ErrNotFound` → `404`, unique constraint → `409 Conflict`, internal error → log detail + return generic `500`)**
- [ ] **Task 10.3: Implement panic/exception recovery middleware**
  - Log stack trace + `request_id`, return `500`, keep process alive.

---

## Group 11 — Production Middleware Pipeline

- [ ] **Task 11.1: Request ID middleware (propagate `X-Request-Id` or generate UUID)**
- [ ] **Task 11.2: Structured access-log middleware (`{{LOG_LIB}}`: method, path, status, bytes, latency_ms, request_id)**
- [ ] **Task 11.3: CORS middleware (explicit allowed origins + `OPTIONS` `204` preflight)**
- [ ] **Task 11.4: Per-request timeout middleware (propagated via context)**
- [ ] **Task 11.5: Per-IP rate limiter middleware (`429 Too Many Requests` + `Retry-After`)**

---

## Group 12 — Concurrency, Worker Pool & Request Cancellation

- [ ] **Task 12.1: Build bounded `WorkerPool` (buffered channel, fixed workers, backpressure error when full, `WaitGroup` drain)**
- [ ] **Task 12.2: Enqueue post-commit audit/email job after `POST /items`**
  - Verify HTTP response returns immediately while worker logs later.
- [ ] **Task 12.3: Test DB query cancellation (`pg_sleep`) on client abort (`curl --max-time 1`)**

---

## Group 13 — Graceful Shutdown & Server Lifecycle

- [ ] **Task 13.1: Trap `SIGINT`/`SIGTERM` and implement ordered shutdown**
  - Order: stop accepting requests (`server.Shutdown`) → drain `WorkerPool` → close DB pool.
- [ ] **Task 13.2: Manually test zero-drop shutdown during an in-flight 3-second request**

---

## Group 14 — Clean Architecture & Hardened Outbound HTTP Client

- [ ] **Task 14.1: Extract `Service` layer with consumer-side repository interfaces (zero HTTP/DB driver imports in `service`)**
- [ ] **Task 14.2: Group versioned routes under `/api/v1` and `/api/v1/admin`**
- [ ] **Task 14.3: Build hardened outbound HTTP client (explicit timeout, pooled transport, response size limit, retry with exponential backoff + context cancellation)**

---

## Senior Track (Include When `{{INCLUDE_SENIOR_TRACK}} = true`)

### Group 15 — Automated Testing (`Unit` + `HTTP` + `Postgres` + `-race`)
- [ ] **Task 15.1: Table-driven unit tests for `Service` layer using fake/mock repository**
- [ ] **Task 15.2: In-process HTTP handler tests (`httptest.NewRecorder` / `TestClient`)**
- [ ] **Task 15.3: Full router + middleware integration tests (`httptest.NewServer`)**
- [ ] **Task 15.4: Real PostgreSQL repository integration tests against Docker DB**
- [ ] **Task 15.5: Run full suite with race detector & coverage (`go test -race -cover ./...`)**

### Group 16 — SQL Transactions (`FOR UPDATE`), Profiling & Docker
- [ ] **Task 16.1: Add `003_create_orders.sql` migration (`stock` + `orders`, `CHECK (stock >= 0)`)**
- [ ] **Task 16.2: Implement transactional purchase (`BEGIN` → `defer Rollback` → `SELECT ... FOR UPDATE` → `UPDATE` → `INSERT` → `COMMIT`)**
- [ ] **Task 16.3: Write a 20-goroutine concurrency race test confirming zero overselling**
- [ ] **Task 16.4: Expose profiling/metrics (`pprof` / Prometheus `/metrics`) on an internal-only port**
- [ ] **Task 16.5: Multi-stage non-root `Dockerfile` + verify full stack via `docker compose up --build`**

---

## Group 17 — Capstone: Build One Production-Grade App Manually

Combine **all** groups above into one complete project:
- **Option A — Multi-Tenant Webhook & Event Delivery Engine:** Tenants, endpoints, events, delivery attempts, HMAC-SHA256 signing, bounded worker pool with exponential backoff retries, idempotency keys, `-race` tests.
- **Option B — Flash-Sale Inventory & Order Reservation API:** Users, products, reservations, orders, atomic `SELECT ... FOR UPDATE` transactions, background expiration worker, rate limiting, concurrency stress tests.
- **Option C — URL Shortener & Analytics Service:** Short links, Redis/DB caching, async click-event worker pool, structured logs, metrics.

---

## Cheat Sheet — Standard Verification Commands

```bash
# Health & Headers
curl -i http://127.0.0.1:{{PORT}}/healthz
curl -v http://127.0.0.1:{{PORT}}/api/v1/items

# JSON POST
curl -i -X POST http://127.0.0.1:{{PORT}}/api/v1/items \
  -H "Content-Type: application/json" \
  -H "X-API-Key: dev-secret-key" \
  -d '{"name": "Laptop", "price": 999.0}'

# File Upload
curl -X POST http://127.0.0.1:{{PORT}}/api/v1/upload -F "file=@test.txt"

# Docker & Postgres
docker compose up -d
docker compose ps
docker compose logs -f postgres
docker exec -it <postgres-container> psql -U <user> -d <db>
```

---

## The Golden Pattern (Replace With Target Stack's Idiomatic Code)

> Fill this section with the **single canonical 20–30 line flow** for your chosen language/framework:
> `HTTP Request -> Parse & Validate -> Service (Context + Business Logic + Tx) -> Map Domain Errors -> JSON Response`.

```text
// Paste a 20-30 line idiomatic reference snippet for {{LANGUAGE}} + {{FRAMEWORK}} + {{DB_LAYER}} here
// so every handler you write manually follows the exact same clean pattern.
```

---

## How to Generate a New Mini-Step `TASK_LIST.md` From This Template

Whenever you want to learn a new language or framework, use this prompt:

> *"Read `TASK_LIST_TEMPLATE.md` and `LEARNING_LAB_TEMPLATE.md`. Using the strict mini-step pattern (one atomic file, method, or check per task — never bundle multiple features into a single task), generate a complete `TASK_LIST_<stack>.md` for **Language:** `<X>`, **Framework:** `<Y>`, **Database Layer:** `<Z>`, **Include Senior Track:** `<Yes/No>`. Include exact file paths, symbol names, `curl`/DB/`test` verification commands, Cheat Sheet, and Golden Pattern. Do not write the application source code."*
