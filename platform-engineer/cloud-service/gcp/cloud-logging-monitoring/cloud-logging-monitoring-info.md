# Google Cloud Observability (Cloud Logging, Cloud Monitoring & Audit Logs)

## Short Summary (TL;DR)
* **What it is:** GCP's built-in observability & audit suite (the GCP equivalent of **AWS CloudWatch + CloudTrail** / **Azure Monitor**)—includes **Cloud Logging**, **Cloud Monitoring**, **Managed Service for Prometheus**, **Cloud Trace**, and **Cloud Audit Logs**.
* **How it works:** GKE, Cloud Run, GCE, and Cloud SQL automatically stream stdout logs, metrics, and API audit logs with zero extra agent setup; **Log Sinks** route long-term logs to GCS/BigQuery, and **Alerting Policies** notify Slack/PagerDuty.
* **Real-world production use:** Instant centralized stdout logging for GKE & Cloud Run, Managed Prometheus scraping for Kubernetes metrics, and Cloud Audit Logs tracking every IAM/infra change.
* **Cost:** **First 50 GiB of logs/month FREE** (every project!), then **`$0.50/GiB`** ingested (+ `$0.01/GiB-mo` after 30 days); **GCP platform metrics & Admin Activity Audit Logs are `$0` (free!)**.

---

## 1. What Is Google Cloud Observability?
Out of the box, every GCP Project includes **Cloud Logging** (with 30-day default retention!), **Cloud Monitoring**, **Cloud Trace**, and **Cloud Audit Logs**—making GCP's default observability experience one of the cleanest across all clouds.

---

## 2. How Does It Work?
1. **Cloud Audit Logs:** `Admin Activity` logs (who created/deleted GKE, IAM, Cloud SQL) are **always on and 100% free** for 400 days!
2. **Log Exclusion Filters & Sinks:** Drop noisy health-check HTTP 200 logs at ingestion (saves `$0.50/GiB`) and archive compliance logs to GCS Archive (`$0.0012/GB`).
3. **Managed Service for Prometheus (GMP):** Scrapes standard `/metrics` endpoints in GKE without managing Prometheus storage.

---

## 3. How It Is Used in Real-World Production Apps
* **GKE + Cloud Run Monitoring:** Set Alerting Policies for HTTP 5xx spikes, Cloud SQL CPU/Disk > 80%, and Billing Budget alerts wired to Slack/PagerDuty.

---

## 4. What Is the Cost?
* **Cloud Logging:** First **50 GiB/month FREE** per project; then **`$0.50/GiB`** ingested (30 days retention free).
* **Admin Activity Audit Logs:** **`$0.00` (Free)**.
* **Cloud Monitoring:** Platform metrics are **free**; custom/Prometheus samples cost `~$0.15` per million samples (first 50M/mo free).
