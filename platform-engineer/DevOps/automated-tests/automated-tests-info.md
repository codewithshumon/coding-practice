# Automated Tests in CI/CD (Test Pyramid, Unit, Integration & E2E)

## Short Summary (TL;DR)
* **What it is:** Running automated code verification on every PR and merge—covering **unit, integration, contract, smoke, and end-to-end (E2E) tests**—to block regressions before users see them.
* **How it works:** Follow the **Test Pyramid**: many fast **unit tests** (ms), focused **integration tests** against real DBs/Redis (**Testcontainers** / service containers), and a lean set of critical **E2E tests** (Playwright/Cypress).
* **Real-world production use:** Requiring green unit/integration suites as **branch protection gates** on PRs, running smoke tests immediately post-deploy, and quarantining flaky tests.
* **Cost:** **Test frameworks (pytest, Jest, Vitest, Playwright, k6) are `$0.00` (Free)**.

---

## 1. Balancing Speed & Confidence
Running 200 slow flaky browser tests on every PR makes developers hate CI. Keep fast unit/integration tests blocking on PRs, and run heavy E2E/load tests on `staging` or nightly.

---

## 2. How Does It Work?
1. **Unit Tests:** Isolated logic with mocks (`pytest`, `go test`, `vitest`) — finish in seconds.
2. **Integration Tests:** Spin ephemeral Postgres/Redis/Kafka containers right in CI (`services:` or **Testcontainers**) to test real SQL queries & migrations.
3. **Smoke & E2E:** Hit live deployed staging URLs with Playwright / `curl` / `k6` after deployment to verify critical user flows (login, checkout, healthz).
4. **Flaky Test Discipline:** Track flakiness—fix or quarantine immediately, because developers ignore red builds that "usually pass on retry".

---

## 3. How It Is Used in Real-World Production Apps
* **PR Gate + Post-Deploy Check:** Fast checks gate merge; automated smoke tests trigger instant rollback if `prod` breaks post-deploy.

---

## 4. What Is the Cost?
* **`$0.00` (OSS tooling + CI runner compute)**.
