# Jest (JavaScript / TypeScript Testing Framework)

## Short Summary (TL;DR)
* **What it is:** Meta's zero-config, widely adopted **JavaScript & TypeScript testing framework** for unit tests, integration tests, mocking, and code coverage (`--coverage`).
* **How it works:** Runs test files (`*.test.ts` / `*.spec.ts`) in parallel isolated workers, provides `describe`/`it`/`expect` assertions, built-in spies/mocks (`jest.fn()`, `jest.mock()`), and works out-of-the-box with **NestJS**, **Express**, **Next.js**, and **React Testing Library**.
* **Real-world production use:** Runs in CI (`lint-and-test` job) on every PR to verify business logic, API controllers, and services before building Docker images—often paired with **Supertest** for HTTP integration tests.
* **Cost:** **`$0.00` (100% Free & Open Source, MIT)**; runs fast on standard CI runners (for ultra-fast ESM/Vite projects, **Vitest** is the modern drop-in alternative).

---

## 1. What Is Jest?
**Jest** is the default testing framework for NestJS and many Node.js/React codebases, bundling a test runner, assertion library, mocking engine, and Istanbul coverage reporter in one package.

---

## 2. How Does It Work?
1. **Test Pyramid Fit:** Ideal for fast unit tests (pure functions, services) and API integration tests (NestJS `Test.createTestingModule` + Supertest).
2. **Mocking & Isolation:** Mock external Stripe/Twilio/OpenAI HTTP calls cleanly while testing real validation and error paths.

---

## 3. How It Is Used in Real-World Production Apps
* **PR Quality Gate:** `npm test -- --ci --coverage` runs in GitHub Actions/Jenkins on every PR, failing the build if tests fail or coverage drops below threshold.

---

## 4. What Is the Cost?
* **Jest / Supertest / React Testing Library:** **`$0.00` (Free & Open Source)**.
