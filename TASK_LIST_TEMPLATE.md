# Universal App-Building Task List Template (Any Language / Any Framework)

> **Purpose of this file:** This is a reusable blueprint modeled after [TASK_LIST.md](TASK_LIST.md).
> Use it to create a step-by-step, manual build checklist for **any backend language or framework**
> (e.g., Go + `net/http`, Go + Echo/Gin, Rust + Axum, TypeScript + NestJS, Python + FastAPI, Java + Spring Boot).
>
> **How to use it:**
> 1. Copy this file to `TASK_LIST_<framework>.md` (or ask an assistant: *"Using `TASK_LIST_TEMPLATE.md`, generate a concrete `TASK_LIST.md` for `<Language + Framework + DB>`"*).
> 2. Replace every `{{PLACEHOLDER}}` with concrete, idiomatic tools, packages, folder names, and commands for that stack.
> 3. Work through each task **manually** — write the code yourself, run the server, and verify every task with `curl`, tests, and DB inspection before checking `[x]`.

---

## Stack Blueprint (Fill This In First)

| Slot | Description | Example (Go Senior Stack) | Example (FastAPI Stack) |
| :--- | :--- | :--- | :--- |
| `{{LANGUAGE}}` | Target language & version | Go 1.23+ | Python 3.12 |
| `{{FRAMEWORK}}` | Web router / framework | `net/http` (stdlib) or `Echo` | `FastAPI` |
| `{{DB_ENGINE}}` | Primary database | PostgreSQL 16 (Docker) | PostgreSQL 16 (Docker) |
| `{{DB_LAYER}}` | Driver / query builder / ORM | `pgx/v5` + `sqlc` | `SQLAlchemy` + `psycopg2` |
| `{{MIGRATION_TOOL}}` | Schema migration tool | `goose` or `golang-migrate` | `alembic` |
| `{{VALIDATION_LIB}}` | Input & schema validation | `go-playground/validator` | `Pydantic` |
| `{{CONFIG_LIB}}` | Env & config loader | `caarlos0/env` or `viper` | `pydantic-settings` |
| `{{LOG_LIB}}` | Structured logger | `log/slog` (stdlib) | `structlog` / `logging` |
| `{{TEST_TOOLS}}` | Testing & HTTP test tools | `testing`, `net/http/httptest`, `testify` | `pytest`, `httpx` |
| `{{PROJECT_NAME}}` | Folder & module name | `go-senior-lab` | `fastapi-learn` |
| `{{PORT}}` | Local server port | `8080` | `4000` |

---

## Rules for Every Task Inside a Generated `TASK_LIST.md`

Every task you generate from this template must follow these 4 rules:
1. **Concrete file paths & symbol names** — state the exact file to create/edit and the exact function, struct, interface, or handler names.
2. **Real database from Group 0** — no fake in-memory maps/dicts after Group 1; spin up a real DB via Docker Compose.
3. **One testable outcome per task** — every task (or group end) must include an exact `curl`, SQL check, or test command to verify it works (both happy path and error path).
4. **Idiomatic to the target stack** — do not translate Python/JS habits literally; use the target language's standard conventions (e.g., interfaces, explicit error handling, `context.Context` in Go).

---

# Template: `{{PROJECT_NAME}}` — Task Checklist (`{{LANGUAGE}}` / `{{FRAMEWORK}}`)

> **How to use:** Work through each group in order. Mark `[x]` only after you write the code manually and verify the expected output.

---

## Group 0 — Project Setup + Docker + Database

- [ ] **Task 0.1: Create project folder & initialize module/package manager**
  - Action: `mkdir {{PROJECT_NAME}} && cd {{PROJECT_NAME}}` + init command (`go mod init`, `uv init`, `npm init`, etc.)
- [ ] **Task 0.2: Create `docker-compose.yml`**
  - Services: `{{DB_ENGINE}}` (with healthcheck + persistent volume) + optional DB admin UI / Redis if needed.
- [ ] **Task 0.3: Start & verify containers**
  - Verify: `docker compose up -d` and `docker compose ps` show `(healthy)`.
- [ ] **Task 0.4: Create `.gitignore` and `.env.example` / `.env`**
  - Include: `HOST`, `PORT={{PORT}}`, `ENV`, `LOG_LEVEL`, `DATABASE_URL`.
- [ ] **Task 0.5: Install core dependencies**
  - Framework (`{{FRAMEWORK}}`), DB layer (`{{DB_LAYER}}`), config (`{{CONFIG_LIB}}`), validation (`{{VALIDATION_LIB}}`).
- [ ] **Task 0.6: Create idiomatic folder structure**
  - Example layout: entry point (`cmd/api/`), config, DB/repository, domain models/schemas, handlers/routes, middleware.
- [ ] **Task 0.7: Implement configuration loader (`config`)**
  - Load env vars into a strongly typed config struct/object and fail fast on missing required vars.
- [ ] **Task 0.8: Implement database connection + connection pool**
  - Create DB pool/client with sensible pool limits (`max_conns`, `idle_timeout`, `conn_lifetime`).
- [ ] **Task 0.9: Verify DB connectivity**
  - Run a startup ping / `SELECT 1` check and print/log `"Database connected"`.

---

## Group 1 — First Route & Server Lifecycle (Hello World)

- [ ] **Task 1.1: Create health & hello handler**
  - `GET /` -> `{"message": "Hello, World!"}`
  - `GET /healthz` (or `/ping`) -> runs DB ping and returns `200 OK` (`{"status": "ok"}`) or `503` if DB is down.
- [ ] **Task 1.2: Wire entry point (`main`)**
  - Load config, initialize DB pool, register routes, start HTTP server on `127.0.0.1:{{PORT}}`.
- [ ] **Task 1.3: Verify with browser & `curl`**
  - `curl -i http://127.0.0.1:{{PORT}}/`
  - `curl -i http://127.0.0.1:{{PORT}}/healthz`

---

## Group 2 — Schema, Models & Full CRUD (Real DB)

- [ ] **Task 2.1: Define primary table schema (`items`)**
  - Fields: `id`, `name`, `price`, `description` (nullable), `in_stock` (bool, default true), `created_at`, `updated_at`.
  - Apply schema via migration (`{{MIGRATION_TOOL}}`) or SQL init script.
- [ ] **Task 2.2: Define Request/Response DTOs (Schemas/Structs)**
  - `CreateItemInput`, `UpdateItemInput` (full), `PatchItemInput` (optional/pointer fields), `ItemResponse`.
- [ ] **Task 2.3: Implement Repository / Store layer**
  - Separate SQL/DB queries from HTTP handlers (`List`, `GetByID`, `Create`, `Update`, `Patch`, `Delete`).
- [ ] **Task 2.4: Implement `GET /items` — list all items**
- [ ] **Task 2.5: Implement `GET /items/{id}` — get one item (return `404` if missing)**
- [ ] **Task 2.6: Implement `POST /items` — create item (return `201 Created`)**
- [ ] **Task 2.7: Implement `PUT /items/{id}` — full replace (`404` if missing)**
- [ ] **Task 2.8: Implement `PATCH /items/{id}` — partial update (update only provided fields)**
- [ ] **Task 2.9: Implement `DELETE /items/{id}` — remove item (return `204 No Content`)**
- [ ] **Task 2.10: Verify full CRUD with `curl` + inspect rows directly in DB**

---

## Group 3 — Path Parameters & Type Constraints

- [ ] **Task 3.1: Integer/UUID path param (`GET /users/{id}`)**
  - Verify valid ID succeeds; invalid ID (e.g. `/users/abc`) returns `400` or `422`.
- [ ] **Task 3.2: String path param (`GET /users/{username}/profile`)**
- [ ] **Task 3.3: Multiple path params (`GET /orgs/{org}/repos/{repo}`)**
- [ ] **Task 3.4: Constrained enum/allowed-value param (`GET /catalog/{category}`)**
  - Allow only `books | movies | music`; reject others with `400`/`422`.

---

## Group 4 — Query Parameters & DB-Backed Filtering

- [ ] **Task 4.1: Required + default query params (`GET /search?q=...&page=1`)**
  - Missing `q` must return `400`/`422`.
- [ ] **Task 4.2: Dynamic DB filtering (`GET /items/filter?name=...&max_price=...&in_stock=...`)**
  - Combine optional filters safely (parameterized queries — zero SQL injection).
- [ ] **Task 4.3: Validated pagination (`GET /items?page=1&limit=10` or `skip`/`limit`)**
  - Enforce bounds (`limit` between `1` and `100`).
- [ ] **Task 4.4: List query param (`GET /items/by-ids?ids=1&ids=3`)**
  - Query DB with `WHERE id = ANY(...)` / `IN (...)`.

---

## Group 5 — Request Body, Nested Payloads & Validation

- [ ] **Task 5.1: Create second table (`users`) with unique constraints**
  - Fields: `id`, `username` (unique), `email` (unique), `password_hash`, `role`, `created_at`.
- [ ] **Task 5.2: Nested request struct/model (`Address` inside `RegisterUserRequest`)**
  - Include array/slice field (`tags`) and field-level validation rules (email format, min/max length, required).
- [ ] **Task 5.3: Reject unknown/malformed JSON fields cleanly**
  - Test invalid JSON, missing required fields, and bad types -> clear structured `400`/`422` error JSON.

---

## Group 6 — Response Serialization & Field Filtering

- [ ] **Task 6.1: Never leak internal DB fields (`password_hash`) in API responses**
  - Map DB models to explicit response DTOs.
- [ ] **Task 6.2: Omit/format optional/null fields consistently**
- [ ] **Task 6.3: Standardize JSON envelope or collection metadata (`items`, `total`, `page`)**

---

## Group 7 — Headers, Cookies & Content Negotiation

- [ ] **Task 7.1: Read standard & custom request headers (`User-Agent`, `X-Request-Id`)**
- [ ] **Task 7.2: Set custom response headers (`X-Request-Id`)**
- [ ] **Task 7.3: Read & set HTTP cookies (`HttpOnly`, `SameSite`, `Secure` flags)**
- [ ] **Task 7.4: Verify headers and `Set-Cookie` using `curl -v`**

---

## Group 8 — Status Codes & Redirects

- [ ] **Task 8.1: `201 Created` (with `Location` header where appropriate)**
- [ ] **Task 8.2: Dynamic status code (`200 OK` vs `201 Created` on upsert)**
- [ ] **Task 8.3: `204 No Content` (empty body on delete)**
- [ ] **Task 8.4: `301`/`302` redirect**
- [ ] **Task 8.5: `409 Conflict` on duplicate unique constraint (e.g., duplicate email)**

---

## Group 9 — Form Data & File Uploads

- [ ] **Task 9.1: URL-encoded form handling (`POST /login`)**
- [ ] **Task 9.2: Single file upload (`POST /upload`) with size limit & MIME check**
- [ ] **Task 9.3: Multiple file uploads (`POST /upload-multiple`)**
- [ ] **Task 9.4: Mixed multipart form fields + file (`POST /profile`)**
- [ ] **Task 9.5: Verify with `curl -F` and test oversized file rejection (`413`)**

---

## Group 10 — Dependency Injection & Authentication

- [ ] **Task 10.1: Inject DB / Service dependencies into handlers cleanly (no global singletons)**
- [ ] **Task 10.2: Reusable pagination extractor/helper**
- [ ] **Task 10.3: Password hashing (`bcrypt` / `argon2id`) & user login**
- [ ] **Task 10.4: Auth guard (API Key or JWT Bearer token middleware/dependency)**
- [ ] **Task 10.5: Role-based access check (RBAC: `admin` vs `user`)**
  - Test unauthenticated (`401`) and unauthorized (`403`) responses.

---

## Group 11 — Centralized Error Handling

- [ ] **Task 11.1: Define domain errors (`ErrNotFound`, `ErrConflict`, `ErrValidation`, `ErrUnauthorized`)**
- [ ] **Task 11.2: Map domain errors to consistent JSON error format (`code`, `message`, `request_id`)**
- [ ] **Task 11.3: Hide internal 500 stack traces from clients while logging full context on server**
- [ ] **Task 11.4: Test `400`, `401`, `403`, `404`, `409`, `500`**

---

## Group 12 — Middleware Pipeline

- [ ] **Task 12.1: Request ID middleware (propagate incoming `X-Request-Id` or generate UUID)**
- [ ] **Task 12.2: Structured request logging middleware (method, path, status, latency_ms, request_id)**
- [ ] **Task 12.3: Panic/exception recovery middleware (returns `500` instead of crashing process)**
- [ ] **Task 12.4: CORS middleware with explicit allowed origins**
- [ ] **Task 12.5: Rate limiting middleware (return `429 Too Many Requests` + `Retry-After`)**

---

## Group 13 — Background Jobs & Async Processing

- [ ] **Task 13.1: In-process async worker / background task after DB commit (e.g., audit log or simulated email)**
- [ ] **Task 13.2: Bounded worker pool or job queue (prevent unbounded goroutine/thread spawning)**
- [ ] **Task 13.3: Verify HTTP response returns immediately while worker completes in logs**

---

## Group 14 — Real-Time Communication (WebSockets / SSE)

- [ ] **Task 14.1: Echo WebSocket endpoint (`/ws/echo`)**
- [ ] **Task 14.2: Broadcast / room manager (`/ws/chat`) with clean client disconnect handling**
- [ ] **Task 14.3: Server-Sent Events (`/events`) or real-time heartbeat with context cancellation**

---

## Group 15 — API Versioning & Modular Routing

- [ ] **Task 15.1: Group routes under `/api/v1/...`**
- [ ] **Task 15.2: Separate public routes vs authenticated routes vs `/api/v1/admin` routes**
- [ ] **Task 15.3: Apply group-level auth middleware only to protected route groups**

---

## Senior Track (Required If Targeting Senior Backend Roles)

### Group 16 — Migrations, Transactions & Data Integrity
- [ ] **Task 16.1: Versioned up/down SQL migrations (`{{MIGRATION_TOOL}}`)**
- [ ] **Task 16.2: Multi-step DB transaction (`BEGIN` -> debit/reserve -> insert order -> `COMMIT` / `ROLLBACK`)**
- [ ] **Task 16.3: Optimistic locking (`version` column) or `SELECT ... FOR UPDATE` for race-condition safety**
- [ ] **Task 16.4: Verify concurrency safety (send parallel `curl` requests and confirm no double-spend / negative stock)**

### Group 17 — Timeouts, Context Propagation & Graceful Shutdown
- [ ] **Task 17.1: Enforce HTTP server read/write/idle timeouts & per-request context timeout**
- [ ] **Task 17.2: Pass request `context` down to every DB query and external call (cancel query if client disconnects)**
- [ ] **Task 17.3: Graceful shutdown on `SIGINT`/`SIGTERM` (stop accepting new requests, finish in-flight requests, close DB pool)**

### Group 18 — Testing (`Unit` + `Integration`)
- [ ] **Task 18.1: Table-driven unit tests for service/business logic (using mocked repository interface)**
- [ ] **Task 18.2: HTTP handler tests (`httptest` / test client) checking status codes, headers, and JSON**
- [ ] **Task 18.3: Real PostgreSQL integration tests (Docker / Testcontainers) running migrations + full CRUD + transaction rollback**
- [ ] **Task 18.4: Race detector / coverage check (`go test -race ./...` or equivalent)**

### Group 19 — Observability & Production Readiness
- [ ] **Task 19.1: Structured JSON logging (`{{LOG_LIB}}`) with `request_id` and `user_id` correlation**
- [ ] **Task 19.2: Prometheus `/metrics` endpoint (request count, latency histogram, error rate, DB pool stats)**
- [ ] **Task 19.3: Multi-stage `Dockerfile` producing a minimal non-root production image**
- [ ] **Task 19.4: Linter + CI check (`golangci-lint`, `govulncheck` / stack equivalents)**

---

## Group 20 — Capstone: Build Your Own Production-Grade App Manually

Combine **all** groups above into one complete project (no tutorial copy-pasting):
- **Option A: Order & Inventory Service** (Users, Products, Orders, atomic stock reservation transaction, idempotency key, background webhook/notification, integration tests).
- **Option B: Multi-Tenant SaaS Task/Project API** (Organizations, RBAC roles, JWT auth, cursor pagination, audit logs, rate limiting, metrics).
- **Option C: URL Shortener / Webhook Delivery Engine** (High-read caching with Redis, async retry worker with exponential backoff, click analytics, graceful shutdown).

---

## Cheat Sheet — Standard Verification Commands

```bash
# Health & Headers
curl -i http://127.0.0.1:{{PORT}}/healthz
curl -v http://127.0.0.1:{{PORT}}/api/v1/items

# JSON POST
curl -X POST http://127.0.0.1:{{PORT}}/api/v1/items \
  -H "Content-Type: application/json" \
  -d '{"name": "Laptop", "price": 999.0}'

# Auth Header
curl -H "Authorization: Bearer <TOKEN>" http://127.0.0.1:{{PORT}}/api/v1/admin/stats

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

> Fill this section with the **single canonical flow** for your chosen language/framework:
> `HTTP Request -> Middleware -> Handler (Parse + Validate) -> Service (Context + Business Logic + Tx) -> Repository (Parameterized SQL) -> JSON Response`.

```text
// Paste a 25-40 line idiomatic reference snippet for {{LANGUAGE}} + {{FRAMEWORK}} + {{DB_LAYER}} here
// so every handler you write manually follows the exact same clean pattern.
```

---

## How to Generate a New `TASK_LIST.md` From This Template

Whenever you want to learn a new language or framework, use a prompt like this:

> *"Read `TASK_LIST_TEMPLATE.md` and `TASK_LIST.md`. Using the exact task granularity and verification style of `TASK_LIST.md`, generate a complete `TASK_LIST_<stack>.md` for **Language:** `<X>`, **Framework:** `<Y>`, **Database Layer:** `<Z>`, **Include Senior Track:** `<Yes/No>`. Do not write the application source code — only generate the task checklist with exact file paths, symbol names, and `curl`/test verification commands."*
