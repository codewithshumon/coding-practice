# Distributed Tracing (Spans, Context Propagation & Sampling)

## Short Summary (TL;DR)
* **What it is:** Following a **single user request end-to-end** across microservices, queues, caches, and databases as a waterfall timeline showing **exactly which hop failed or caused latency**.
* **How it works:** Each operation emits a **span** (name, start, duration, tags, error status) linked together by a shared W3C **`traceparent` (`trace_id`)** header propagated over HTTP/gRPC/Kafka—exported via **OpenTelemetry** to **Grafana Tempo, Jaeger, or X-Ray**.
* **Real-world production use:** Spotting N+1 DB queries, hidden 800ms downstream timeouts, slow cold starts, and pinpointing the exact failing microservice out of 30 services in seconds.
* **Cost:** **Jaeger / Grafana Tempo + OTel are `$0.00` (OSS)**; control volume with **sampling**!

---

## 1. Metrics vs Logs vs Traces
* **Metrics:** *"Checkout latency p99 spiked to 2.4s!"* (Aggregate alert)
* **Traces:** *"1.9s was spent inside `payment-svc` waiting on 14 sequential SQL calls!"* (Exact bottleneck hop)
* **Logs:** *"Connection pool exhausted on `db-primary` at 14:02:11Z!"* (Detailed event context)

---

## 2. How Does It Work?
1. **Context Propagation:** Pass standard **W3C Trace Context** (`traceparent`) header across every HTTP, gRPC, and async queue boundary so spans stitch into one unified trace tree.
2. **Sampling (Saves 90% Cost!):** Sample **100% of errors and slow requests** (tail-based sampling in OTel Collector) and **1–10% of normal fast 200 OK traffic**.
3. **Trace-to-Logs Linking:** Inject `trace_id` into every JSON log line for instant pivoting in Grafana.

---

## 3. How It Is Used in Real-World Production Apps
* **Auto-Instrumentation:** Add OpenTelemetry SDK/operator once to capture HTTP, SQL, Redis, and gRPC spans automatically without hand-instrumenting every function.

---

## 4. What Is the Cost?
* **Grafana Tempo (S3-backed) / Jaeger:** **`$0.00` (OSS)** + cheap S3 storage.
