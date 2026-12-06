# Playwright (Cross-Browser E2E & API Testing)

## Short Summary (TL;DR)
* **What it is:** Microsoft's modern, ultra-fast **cross-browser End-to-End (E2E) and API testing framework** supporting **Chromium, Firefox, and WebKit (Safari)** across Windows, Linux, and macOS.
* **How it works:** Controls browsers out-of-process via DevTools/WebDriver protocols with isolated **BrowserContexts** (no shared cookies/state between tests!), auto-waiting, **Trace Viewer** (full DOM + network + console replay), and native parallel sharding (`--shard=1/4`).
* **Real-world production use:** Industry favorite for fast, zero-flake E2E suites (Next.js/React auth, multi-tab WebSocket/Socket.IO tests, Stripe/bKash checkout flows) and headless PDF/visual regression checks in CI.
* **Cost:** **`$0.00` (100% Free & Open Source, Apache-2.0)**—even parallel sharding across CI runners is completely free!

---

## 1. What Is Playwright?
**Playwright** solves Cypress's main limitations (no multi-tab/multi-origin limits, full Safari/WebKit support, faster parallel workers, and free CI sharding).

---

## 2. How Does It Work?
1. **Isolated BrowserContexts:** Each test gets a fresh incognito-like context in ~10 ms (test 2 users chatting over WebSocket in 1 test!).
2. **Trace Viewer:** On CI failure, download `trace.zip` and inspect every click, network request, and console error frame-by-frame.

---

## 3. How It Is Used in Real-World Production Apps
* **Sharded CI E2E Gate:** GitHub Actions runs 4 parallel `--shard=1/4`..`4/4` jobs against `staging-api.localtest.me` (or `staging`) before promoting a release to `prod`.

---

## 4. What Is the Cost?
* **Playwright (including parallelization & sharding):** **`$0.00` (Free)**.
