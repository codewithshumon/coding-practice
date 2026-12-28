# Metrics (Counters, Gauges, Histograms & Golden Signals)

## Short Summary (TL;DR)
* **What it is:** Compact, numeric **time-series measurements** sampled over time (`cpu_usage`, `http_requests_total`, `p99_latency_ms`)—the cheapest, fastest signal for dashboards, autoscaling, and alerting.
* **How it works:** Stored as `(metric_name, labels, timestamp, float64)` in TSDBs (**Prometheus**, VictoriaMetrics, CloudWatch, Datadog). Types: **Counter** (only rises), **Gauge** (goes up/down), **Histogram** (bucketed latency/size distributions).
* **Real-world production use:** Alerting on the **Four Golden Signals** (Latency, Traffic, Errors, Saturation), powering HPA/KEDA, and building SLO burn-rate alerts.
* **Cost:** **Prometheus / VictoriaMetrics OSS are `$0.00`**; watch SaaS custom metric cardinality bills!

---

## 1. The Cardinality Trap (CRITICAL!)
Adding unbounded labels (like `user_id`, `request_id`, `email`, or full raw URL with UUIDs) creates **millions of unique time series**—blowing up Prometheus RAM or racking up huge Datadog/CloudWatch bills! Use bounded labels only (`method`, `route_template`, `status_class`, `service`).

---

## 2. How Does It Work?
1. **Metric Types:**
   * **Counter:** `http_requests_total` (always query with `rate()` or `increase()`!).
   * **Gauge:** `memory_available_bytes`, `queue_depth`.
   * **Histogram:** `http_request_duration_seconds_bucket` (compute **p50/p95/p99** with `histogram_quantile()`).
2. **Four Golden Signals (Google SRE):** **Latency**, **Traffic**, **Errors**, **Saturation** (CPU/RAM/disk/pool fullness).

---

## 3. How It Is Used in Real-World Production Apps
* **Pillar #1 of Observability:** Alert & detect fast via **Metrics** → locate affected request via **Traces** → read exact root-cause error via **Logs**.

---

## 4. What Is the Cost?
* **Self-hosted Prometheus/VictoriaMetrics:** **`$0.00`** (+ storage/RAM).
