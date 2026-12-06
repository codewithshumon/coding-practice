# Cypress (End-to-End & Component Testing)

## Short Summary (TL;DR)
* **What it is:** A developer-friendly **browser End-to-End (E2E) and component testing framework** that runs inside the same event loop as your web app (React, Next.js).
* **How it works:** Launches a real Chromium/Firefox/Electron browser, executes `cy.visit()`, `cy.get()`, `cy.intercept()`, automatically waits/retries DOM assertions (no flaky `sleep()`), and records **time-travel snapshots, screenshots, and videos** on failure.
* **Real-world production use:** Tests critical user journeys (login, checkout, POS invoicing, dashboard CRUD) against a `staging` or ephemeral Docker Compose/K8s preview environment in CI.
* **Cost:** **Cypress CLI / Open Source runner is `$0.00` (MIT)**; **Cypress Cloud** (parallelization dashboard + flake analytics) has a free tier (500 test results/mo) and paid plans from `$75/mo`.

---

## 1. What Is Cypress?
**Cypress** excels at interactive frontend debugging with its visual Test Runner, automatic waiting, and `cy.intercept()` network stubbing.

---

## 2. How Does It Work?
1. **In-Browser Execution:** Runs directly alongside your React/Next.js app, giving instant DOM access and automatic retry-ability.
2. **Network Stubbing (`cy.intercept`):** Stubs slow third-party APIs or asserts real backend API responses (`POST /api/orders` $\rightarrow$ `201`).

---

## 3. How It Is Used in Real-World Production Apps
* **CI Smoke & Regression Suite:** Runs headless (`npx cypress run`) in GitHub Actions after deploying to `staging`, uploading failure screenshots/videos as CI artifacts.

---

## 4. What Is the Cost?
* **Cypress Open-Source Test Runner:** **`$0.00` (Free)**.
* **Cypress Cloud (optional dashboard):** Free up to 500 results/mo; Team from `$75/mo`.
