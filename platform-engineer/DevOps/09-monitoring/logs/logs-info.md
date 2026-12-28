# Logs (Structured JSON, Correlation IDs, Retention & Cost Control)

## Short Summary (TL;DR)
* **What it is:** Timestamped, immutable records of discrete application and infrastructure events—essential for answering **"WHY did this request fail?"** once metrics or alerts spot a spike.
* **How it works:** Services write **structured JSON lines** to `stdout`/`stderr` (including `level`, `service`, `trace_id`, `request_id`, `err`); collectors (**Fluent Bit / Grafana Alloy / OTel**) ship them to **Loki, ELK/OpenSearch, or CloudWatch**.
* **Real-world production use:** Root-cause debugging, security/compliance audit trails (CloudTrail, auth logs), and linking directly from Grafana trace spans to exact error logs.
* **Cost:** **Loki/OpenSearch OSS are `$0.00`** (+ S3 object storage); **CloudWatch Logs `$0.50/GB`**, Datadog/Splunk `$1.50–$2.50+/GB`!

---

## 1. Plaintext vs Structured JSON Logs
Searching `"error"` across messy multiline stack traces is painful. Emitting JSON (`{"ts":"...","level":"error","trace_id":"abc","status":500,"msg":"db timeout"}`) enables instant exact queries, aggregations, and PII scrubbing!

---

## 2. How Does It Work?
1. **Log Levels:** `ERROR` (actionable failures), `WARN` (degraded/retried), `INFO` (key lifecycle events), `DEBUG` (disabled in prod by default — massive bill killer!).
2. **Correlation:** Always include **`trace_id` / `request_id`** so one click jumps from a slow trace directly to all log lines for that request.
3. **Never Log Secrets or PII:** Scrub passwords, `Authorization` headers, tokens, credit cards, and SSNs before emitting.

---

## 3. How It Is Used in Real-World Production Apps
* **Tiered Retention:** Keep hot searchable logs 7–30 days in Loki/OpenSearch/CloudWatch and archive compliance audit logs cheaply in S3 Glacier!

---

## 4. What Is the Cost?
* **Loki + S3:** Very low (~pennies/GB stored vs dollars/GB in proprietary SIEMs).
