# API & Contract Testing (`Supertest`, `Pact`, `OpenAPI`)

## Short Summary (TL;DR)
* **What it is:** Automated testing that verifies **HTTP/gRPC/WebSocket API behavior and request/response schemas** between service providers (`node-api`, `python-api`, `go-api`) and consumers (`Next.js`, mobile apps).
* **How it works:** **API Integration Tests** (`Supertest`, `pytest` + `httpx`) test real endpoints (status codes, auth, validation, DB writes); **Consumer-Driven Contract Tests** (`Pact` or OpenAPI schema diffing) ensure a backend PR never silently renames or breaks a field the frontend depends on.
* **Real-world production use:** Prevents breaking frontend/mobile clients when backend teams refactor NestJS/FastAPI/Go DTOs, and runs 10x faster and more reliably in CI than full browser E2E suites.
* **Cost:** **`$0.00` (Free & Open Source: Supertest, Pact OSS, Schemathesis, Newman)**.

---

## 1. API Testing vs. Contract Testing
* **API Integration Testing (`Supertest` / `httpx`):** Calls `POST /api/invoices` against a test server + Postgres container and asserts `201`, response JSON, and DB state.
* **Contract Testing (`Pact` / OpenAPI):** Frontend records expected API shape (the "contract"), and backend CI verifies it still honors that contract on every PR.

---

## 2. How It Is Used in Real-World Production Apps
* **Polyglot Microservices Gate:** Guarantees `node-api` and `python-api` never break `Next.js` or `go-api` consumers during independent deployments.

---

## 3. What Is the Cost?
* **Supertest / Pact OSS / Newman / OpenAPI Tools:** **`$0.00` (Free)**.
