# Load & Performance Testing (`k6`, `Locust`, `Artillery`)

## Short Summary (TL;DR)
* **What it is:** Simulating realistic and peak user traffic (hundreds/thousands of concurrent requests or WebSockets per second) against your APIs and infrastructure **before** real users hit production.
* **How it works:** Tools like **Grafana k6** (JavaScript/Go engine) or **Locust** (Python) generate virtual users (VUs) hitting `staging` endpoints (`Smoke`, `Load`, `Stress`, `Spike`, `Soak` tests) and measure **p95/p99 latency**, **throughput (RPS)**, **error rate**, and **DB/CPU saturation**.
* **Real-world production use:** Validates HPA autoscaling (`2` $\rightarrow$ `5` Pods), checks PostgreSQL connection pool limits (`PgBouncer`/`RDS Proxy`), catches memory leaks in 2-hour soak tests, and tests WebSocket concurrency (`go-api` dialer).
* **Cost:** **`k6` OSS, `Locust`, and `Artillery` CLI are `$0.00` (Free & Open Source)**; Grafana Cloud k6 (distributed cloud runners) has a free tier (500 VUh/mo) and paid plans.

---

## 1. Types of Load Tests
1. **Smoke Test:** 1–5 VUs for 1 min (verify script & environment work).
2. **Load Test:** Expected normal + peak daily traffic (e.g., 200 RPS for 15 min).
3. **Stress / Breakpoint Test:** Ramp up until something breaks (finds max capacity & bottleneck: CPU vs RDS vs Redis).
4. **Spike Test:** Sudden 10x burst (flash sale) to verify HPA/KEDA/ASG scale-up speed.
5. **Soak (Endurance) Test:** Moderate load for 2–8 hours to catch slow **memory leaks** or DB connection leaks.

---

## 2. How It Is Used in Real-World Production Apps
* **Pre-Launch & CI Thresholds:** `k6` fails CI if `http_req_duration p(95) > 300ms` or `http_req_failed > 1%`, exporting live metrics straight to **Prometheus + Grafana**.

---

## 4. What Is the Cost?
* **k6 OSS / Locust / Hey / Vegeta:** **`$0.00` (Free & Open Source)**.
