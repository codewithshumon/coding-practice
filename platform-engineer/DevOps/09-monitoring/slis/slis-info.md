# SLIs (Service Level Indicators — Measuring User Experience)

## Short Summary (TL;DR)
* **What it is:** The exact, quantitative **ratio metric measuring how reliable your service feels to real users** (e.g., % of good HTTP requests over total valid requests).
* **How it works:** `SLI = (Good Events / Total Valid Events) × 100%` — e.g., `% of non-4xx API requests returning < 500 in under 300ms`. Exclude synthetic bots/bad client inputs carefully.
* **Real-world production use:** Replacing noisy infrastructure-only alerts (`CPU > 80%`) with user-centric reliability metrics across APIs, queues, data pipelines, and checkout flows.
* **Cost:** **`$0.00` (Free — derived from existing Prometheus/APM metrics)**.

---

## 1. Pick SLIs Users Actually Feel
CPU at 95% means nothing if pages load in 50ms with zero errors; CPU at 10% can still be a 100% outage if a DB pool deadlocked!

---

## 2. How Does It Work?
1. **Common SLI Types:**
   * **Availability (APIs):** `non-5xx / total requests`.
   * **Latency (APIs):** `requests <= 300ms / total requests` (prefer threshold ratios over raw averages!).
   * **Freshness (Pipelines/Queues):** `jobs processed within 5 min / total jobs`.
   * **Durability (Storage):** `% of data readable without corruption`.
2. **Where to Measure:** Measure as **close to the user** as practical (CDN/ALB/Ingress edge > internal pod metrics > synthetic blackbox probes).

---

## 3. How It Is Used in Real-World Production Apps
* **Start Simple:** Start with 2–3 SLIs per critical service (Availability + Latency) — don't invent 25 meaningless indicators.

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
