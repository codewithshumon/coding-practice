# Unit & Integration Testing (The Production Testing Pyramid)

## Short Summary (TL;DR)
* **What it is:** The foundational layers of the **Testing Pyramid**: **Unit Tests** (fast, isolated tests of single functions/classes) and **Integration Tests** (testing how modules, HTTP routes, real PostgreSQL/Redis containers, and queues work together).
* **How it works:** Unit tests mock external dependencies (run in milliseconds on every save); Integration tests spin up real ephemeral dependencies (e.g., **Testcontainers** for Postgres/Redis or SQLite/in-memory) and call real HTTP/gRPC endpoints to verify SQL queries, auth guards, and serialization.
* **Real-world production use:** **70% Unit + 20% Integration + 10% E2E**—catches broken DB migrations, DTO validation bugs, and auth bypasses inside CI (`lint-and-test`) before Docker images are ever built.
* **Cost:** **`$0.00` (Free open-source tooling: Jest, Vitest, Pytest, Go `testing`, Testcontainers)**; saves massive engineering/on-call cost by catching bugs before production.

---

## 1. Unit vs. Integration Testing
* **Unit Test:** Tests *one unit* in isolation (e.g., `calculateInvoiceTotal()` or `formatCurrency()`). Super fast (~1 ms/test).
* **Integration Test:** Tests *multiple layers together* (e.g., `POST /api/orders` $\rightarrow$ NestJS Guard $\rightarrow$ Prisma/TypeORM $\rightarrow$ real PostgreSQL container $\rightarrow$ `201 Created`).

---

## 2. How Does It Work?
1. **Testcontainers:** Spins up disposable Docker PostgreSQL/Redis containers during CI tests so your SQL queries are tested against real Postgres—not fake mocks.
2. **Language Stacks:** JS/TS (`Jest`/`Vitest` + `Supertest`), Python (`pytest` + `httpx`), Go (`go test ./...` + `httptest`).

---

## 3. How It Is Used in Real-World Production Apps
* **CI Gate:** `lint-and-test` runs `go test -race ./...`, `pytest`, and `npm test` on every PR before `build-scan-push` runs.

---

## 4. What Is the Cost?
* **All Core Frameworks (`Jest`, `Pytest`, `go test`, `Testcontainers`):** **`$0.00` (Free)**.
