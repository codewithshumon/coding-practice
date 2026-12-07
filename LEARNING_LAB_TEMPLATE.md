# Universal App-Building Learning Lab — Structure Template

> **Purpose:** A reusable blueprint (modeled on the FastAPI Learning Lab pattern) for generating a hands-on, manual, database-backed `TASK_LIST.md` for **any language, framework, or backend stack**.
>
> **Core Philosophy:**
> 1. **Manual coding only** — you write the code yourself, step by step.
> 2. **Real database from Day 1** — no fake in-memory maps/dicts; use Docker + a real DB (e.g., PostgreSQL).
> 3. **Small, testable increments** — every group ends with concrete `curl`, CLI, or browser verification.
> 4. **Framework-agnostic structure** — swap the placeholders below for any stack (Go + `net/http`, Go + Gin/Echo, Rust + Axum, Node + NestJS, Python + FastAPI, etc.).

---

## Stack Configuration (Fill Before Generating a Task List)

| Placeholder | Example (Go Senior Track) | Example (FastAPI) |
|---|---|---|
| `{{LANGUAGE}}` | Go (1.22+) | Python 3.12 |
| `{{FRAMEWORK}}` | `net/http` + `chi` (or `gin` / `echo`) | FastAPI |
| `{{DATABASE}}` | PostgreSQL (`pgx` + `sqlc`) | PostgreSQL (SQLAlchemy) |
| `{{MIGRATION_TOOL}}` | `goose` or `golang-migrate` | Alembic / `create_all` |
| `{{VALIDATION_LIB}}` | `go-playground/validator` or custom | Pydantic |
| `{{PROJECT_NAME}}` | `go-senior-lab` | `fastapi-learn` |
| `{{PORT}}` | `4000` | `4000` |
| `{{INCLUDE_SENIOR_GROUPS}}` | `true` (adds Testing, Concurrency, Prod) | `false` |

---

## Task Writing Rules (Apply to Every Task)

Each task in the generated `TASK_LIST.md` MUST follow this exact anatomy:

- **Checkbox / Title:** `### [ ] Task X.Y: <Action> (<target file>)`
- **What to create / modify:** Exact file path and folder.
- **What code to write:** Clear bullet points of functions, types, routes, or config (guide the design; avoid dumping the full solution unless showing a short idiomatic pattern).
- **How to verify:** Exact `curl`, test command, or DB query, including both the **happy path** and **failure/validation path** (e.g., `201` vs `400`/`422`/`404`).

---

## Template Structure

### Header
```markdown
# {{FRAMEWORK}} Learning Lab — Task Checklist ({{DATABASE}} Edition)

> **How to use:** Work through each group in order. Each task tells you **what to create**,
> **what code to write**, and **how to test it** with curl, tests, or the browser.
> Mark `[x]` as you complete each task.
>
> **Rule:** No fake in-memory storage. Everything runs against a real {{DATABASE}} instance in Docker.
```

---

### Group 0 — Project Setup + Docker + Database + Config
- **Task 0.1:** Create project directory (`{{PROJECT_NAME}}`) and initialize git.
- **Task 0.2:** Create `docker-compose.yml` (Database + optional DB UI like pgAdmin / Adminer + optional Redis).
- **Task 0.3:** Start containers (`docker compose up -d`) and verify health (`docker compose ps`).
- **Task 0.4:** Verify DB access via CLI (`psql` / DB client) or browser UI.
- **Task 0.5:** Initialize language runtime / toolchain (`go mod init`, `venv`, `cargo init`, `package.json`, etc.).
- **Task 0.6:** Install core dependencies (web framework/router, DB driver, config/env loader, validation library).
- **Task 0.7:** Create idiomatic folder structure (e.g., `cmd/`, `internal/handler/`, `internal/service/`, `internal/repository/`, `internal/config/`, `migrations/`).
- **Task 0.8:** Create database connection / pool setup (with connection limits, timeouts, and a `Close()` hook).
- **Task 0.9:** Test DB connection (`SELECT 1` / `Ping()` check).
- **Task 0.10:** Create `.env` (local) and `.env.example` (committed) with `HOST`, `PORT`, `ENVIRONMENT`, `DATABASE_URL`, `LOG_LEVEL`.
- **Task 0.11:** Create typed config loader (reads env vars, validates required fields, fails fast on missing config).
- **Task 0.12:** Create `.gitignore` (binaries, `.env`, IDE files, vendor/venv).
- **Task 0.13:** Create `Makefile` or task runner (`run`, `test`, `migrate-up`, `migrate-down`, `lint`).

---

### Group 1 — Your First Route (Hello World + Health Check)
- **Task 1.1:** Create hello/health route handler:
  - `GET /` → `{"message": "Hello, World!"}`
  - `GET /health` (or `/ping`) → checks DB ping and returns `{"status": "ok"}` (or `503` if DB is down).
- **Task 1.2:** Wire entrypoint (`main`) with config, DB pool, and router.
- **Task 1.3:** Run the server locally on `127.0.0.1:{{PORT}}`.
- **Task 1.4:** Verify in browser and via `curl`.

---

### Group 2 — Database Schema + Migrations + Full CRUD
- **Task 2.1:** Create migration / schema for the primary resource (e.g., `items` table: `id`, `name`, `price`, `description`, `in_stock`, `created_at`, `updated_at`).
- **Task 2.2:** Run migration and verify table exists in DB.
- **Task 2.3:** Define Domain Model + Request/Response DTOs (Create, Update/Patch, Read).
- **Task 2.4:** Implement Repository/DB layer + Handler for full CRUD:
  - `GET /items` — list all items
  - `GET /items/{id}` — get single item (`404` if missing)
  - `POST /items` — create item (`201 Created`)
  - `PUT /items/{id}` — full replace (`404` if missing)
  - `PATCH /items/{id}` — partial update (update only provided fields)
  - `DELETE /items/{id}` — delete item (`204 No Content`, `404` if missing)
- **Task 2.5:** Register routes in main router.
- **Task 2.6:** Test every CRUD endpoint with `curl` and inspect rows directly in the database.

---

### Group 3 — Path Parameters & Type Constraints
- **Task 3.1:** Integer/UUID path param (`GET /users/{id}`) — verify valid ID returns `200`, invalid format (`abc`) returns `400`/`422`.
- **Task 3.2:** String path param (`GET /users/{username}/profile`).
- **Task 3.3:** Multiple nested path params (`GET /orgs/{org}/repos/{repo}`).
- **Task 3.4:** Constrained enum/allowed-values path param (`GET /catalog/{category}` where allowed = `books`, `movies`, `music`; invalid returns `400`/`422`).
- **Task 3.5:** Register and test all valid and invalid cases with `curl`.

---

### Group 4 — Query Parameters & DB-Backed Filtering
- **Task 4.1:** Required + default query params (`GET /search?q=...&page=1`) — missing `q` returns `400`/`422`.
- **Task 4.2:** Dynamic DB filtering (`GET /items/filter?name=...&max_price=...&in_stock=...`) — build parameterized SQL/query safely (no SQL injection).
- **Task 4.3:** Validated pagination (`GET /items?skip=0&limit=10` or `page` & `page_size`, enforce `1 <= limit <= 100`).
- **Task 4.4:** Boolean query param (`GET /items/available?in_stock=false`).
- **Task 4.5:** Multi-value / list query param (`GET /items/by-ids?ids=1&ids=3`).
- **Task 4.6:** Test every combination with `curl`.

---

### Group 5 — Request Body, Nested Structs & Validation
- **Task 5.1:** Create a `users` DB table/model and matching DTOs (`id`, `username`, `email`, `password_hash`, `role`, `created_at`).
- **Task 5.2:** Define nested request payload (`Address` nested inside `UserWithAddress` + slice/array `tags`).
- **Task 5.3:** Enforce field validation rules (required, email format, min/max length, numeric bounds) and return structured `400`/`422` errors on invalid input.
- **Task 5.4:** Test valid and invalid nested JSON payloads with `curl`.

---

### Group 6 — Response Models & Serialization Control
- **Task 6.1:** Separate DB model from API response DTO so sensitive/internal fields (like `password_hash` or `internal_notes`) are never leaked.
- **Task 6.2:** Return list response DTOs (`[]ItemRead`) and single-item response DTOs (`ItemRead`).
- **Task 6.3:** Handle optional/null fields (`omitempty` / `exclude_none`) and compare outputs.
- **Task 6.4:** Test responses with `curl` to confirm internal fields are stripped.

---

### Group 7 — Headers & Cookies
- **Task 7.1:** Read standard request headers (`GET /whoami` → `User-Agent`).
- **Task 7.2:** Read custom request headers (`GET /custom` → `X-Request-Id`).
- **Task 7.3:** Read cookies (`GET /read-cookie` → `session_id`).
- **Task 7.4:** Set HTTP-only / secure cookies in response (`GET /set-cookie`).
- **Task 7.5:** Set custom response headers (`GET /set-headers`).
- **Task 7.6:** Verify all with `curl -v` and `curl -b`.

---

### Group 8 — HTTP Status Codes & Redirects
- **Task 8.1:** Explicit `201 Created` on resource creation (`Location` header optional).
- **Task 8.2:** Dynamic status code (`200 OK` if resource exists/updated, `201 Created` if newly created).
- **Task 8.3:** `204 No Content` with empty body on delete.
- **Task 8.4:** `301`/`302` redirect with `Location` header.
- **Task 8.5:** Verify status lines with `curl -i` / `curl -v`.

---

### Group 9 — Form Data & File Uploads
- **Task 9.1:** `POST /login` accepting `application/x-www-form-urlencoded`.
- **Task 9.2:** `POST /upload` accepting single `multipart/form-data` file (enforce max upload size, return filename + byte size).
- **Task 9.3:** `POST /upload-multiple` accepting multiple files.
- **Task 9.4:** `POST /profile` accepting both form fields and file upload together.
- **Task 9.5:** Test all with `curl -d` and `curl -F`.

---

### Group 10 — Dependency Injection, Context & Auth Guards
- **Task 10.1:** Request-scoped DB / repository injection (or explicit constructor DI in Go).
- **Task 10.2:** Shared pagination extractor/helper reused across endpoints.
- **Task 10.3:** Auth guard middleware/dependency (`X-API-Key` or Bearer JWT) returning `401 Unauthorized` when missing/invalid.
- **Task 10.4:** Role/permission guard (chained on auth guard, returns `403 Forbidden` if not admin).
- **Task 10.5:** Test unauthenticated (`401`), unauthorized (`403`), and admin (`200`) calls.

---

### Group 11 — Error Handling & Consistent Error Envelope
- **Task 11.1:** Define typed domain/sentinel errors (`ErrNotFound`, `ErrConflict`, `ErrValidation`, `ErrUnauthorized`).
- **Task 11.2:** Build centralized error-mapping middleware/handler that translates domain errors into consistent JSON responses (`{"error": {"code": "...", "message": "...", "request_id": "..."}}`).
- **Task 11.3:** Handle DB unique-constraint conflicts (`409 Conflict`) and not-found errors (`404`).
- **Task 11.4:** Add panic recovery middleware so unhandled panics return `500` safely without crashing the server.
- **Task 11.5:** Test `400`, `404`, `409`, and simulated `500`.

---

### Group 12 — Middleware Pipeline
- **Task 12.1:** Request ID middleware (reads incoming `X-Request-Id` or generates a UUID, attaches to context + response header).
- **Task 12.2:** Timing + structured access-log middleware (`X-Response-Time-ms`, method, path, status, latency, request ID).
- **Task 12.3:** CORS middleware (configurable allowed origins/methods/headers).
- **Task 12.4:** Rate-limiting or request-timeout middleware (context deadline per request).
- **Task 12.5:** Verify headers and timeout behavior with `curl -v`.

---

### Group 13 — Background Tasks & Concurrency
- **Task 13.1:** Fire-and-forget post-request task (e.g., simulated email / audit log after DB commit).
- **Task 13.2:** Bounded worker pool / job queue with context cancellation (avoids unbounded goroutines/tasks).
- **Task 13.3:** Verify HTTP response returns immediately while background logs complete asynchronously.

---

### Group 14 — Real-Time Communication (WebSockets / SSE)
- **Task 14.1:** Echo WebSocket (or SSE stream) endpoint.
- **Task 14.2:** Multi-client broadcast / chat hub with safe concurrent client registry.
- **Task 14.3:** Periodic heartbeat / real-time clock stream with clean disconnect handling.
- **Task 14.4:** Test using `websocat`, `wscat`, or browser DevTools console.

---

### Group 15 — Versioning, Clean Layering & Modular Routing
- **Task 15.1:** Organize endpoints under `/api/v1/...`.
- **Task 15.2:** Mount `/api/v1/admin/...` with router-level auth + admin guard middleware.
- **Task 15.3:** Enforce clean separation: `Handler (HTTP) → Service (Business Logic) → Repository (SQL/DB)` so business logic has zero HTTP imports.
- **Task 15.4:** Verify URL hierarchy and route isolation.

---

### Group 16 — Automated Testing *(Essential for Senior Roles)*
- **Task 16.1:** Unit tests for service layer using interface mocks/fakes (table-driven tests).
- **Task 16.2:** HTTP handler tests using in-process test harness (`httptest` / `TestClient`).
- **Task 16.3:** Real PostgreSQL integration tests (transaction rollback per test or `testcontainers`) covering CRUD + constraints.
- **Task 16.4:** Race detector / concurrency test (`go test -race ./...` or framework equivalent).

---

### Group 17 — Production Readiness *(Essential for Senior Roles)*
- **Task 17.1:** Database transactions (`Begin` / `Commit` / `Rollback`) for multi-step operations (e.g., create order + decrement stock atomically).
- **Task 17.2:** Graceful shutdown (trap `SIGINT`/`SIGTERM`, stop accepting connections, drain in-flight requests + background workers, close DB pool).
- **Task 17.3:** Observability: expose Prometheus `/metrics` (request count, latency histogram, DB pool stats) and structured JSON logs.
- **Task 17.4:** Multi-stage `Dockerfile` + run full app + DB together via `docker compose up --build`.

---

### Group 18 — Capstone: Build Your Own Real App (Choose One)
Combine every group above into a complete, multi-table, PostgreSQL-backed project:

- **Option A — Production Task & Team Tracker:** Users, Workspaces, Tasks, Audit Logs; role-based access, filtering, pagination, background notifications, full tests.
- **Option B — Multi-Tenant Webhook & Event Delivery Service:** Subscriptions, Events, Delivery Attempts; HMAC signing, worker pool with exponential backoff retries, idempotency keys, metrics.
- **Option C — E-Commerce Order & Inventory API:** Products, Categories, Orders, Order Items; transactional stock deduction (`SELECT ... FOR UPDATE`), optimistic locking, pagination, admin routes.

---

## Cheat Sheet — Standard Verification Commands

```bash
# Health / GET
curl -i http://127.0.0.1:{{PORT}}/health

# Query & Pagination
curl "http://127.0.0.1:{{PORT}}/items?skip=0&limit=5"

# POST JSON
curl -i -X POST http://127.0.0.1:{{PORT}}/items \
  -H "Content-Type: application/json" \
  -d '{"name": "Laptop", "price": 999.0}'

# Headers & Auth
curl -i -H "X-API-Key: secret" http://127.0.0.1:{{PORT}}/api/v1/admin/stats

# Form & File Upload
curl -X POST http://127.0.0.1:{{PORT}}/login -d "username=alice&password=pass"
curl -X POST http://127.0.0.1:{{PORT}}/upload -F "file=@myfile.txt"

# Docker & DB Inspection
docker compose up -d
docker compose ps
docker compose logs -f postgres
```

---

## The Golden Pattern (Framework-Specific Reference)

When generating a concrete `TASK_LIST.md` from this template, end with one **20–30 line idiomatic snippet** showing how a single route connects:
1. **Request parsing & validation**
2. **Service / DB injection via context or struct**
3. **Structured error handling**
4. **JSON response + status code**

---

## How to Use This File to Generate a New Task List

Prompt yourself (or an AI) with:

> *"Using `LEARNING_LAB_TEMPLATE.md`, generate a complete, step-by-step `TASK_LIST.md` for **{{LANGUAGE}}** using **{{FRAMEWORK}}** and **{{DATABASE}}** to build **{{APP_IDEA}}**. Include Groups 0–18, exact file paths, concrete verification commands, and the Golden Pattern at the end."*
