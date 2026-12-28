# Grafana Loki (Lightweight Log Aggregation)

## Short Summary (TL;DR)
* **What it is:** A horizontally scalable, Prometheus-inspired **log aggregation system** ("like Prometheus, but for logs") built by Grafana Labs—indexes **only labels**, not full log text!
* **How it works:** **Promtail / Grafana Alloy** (DaemonSet on every Kubernetes node) tails container stdout logs, attaches K8s labels (`namespace="prod"`, `app="node-api"`), compresses log chunks, and stores them cheaply in **S3 / GCS / Azure Blob**; queried inside Grafana via **LogQL**.
* **Real-world production use:** Collects centralized logs for all Kubernetes Pods without the heavy RAM/CPU cost of Elasticsearch/ELK—cutting logging infrastructure costs by **60%–80%**.
* **Cost:** **`$0.00` (100% Free & Open Source, AGPLv3)**; stores compressed logs in cheap object storage (`S3` `~$0.023/GB-mo`) instead of expensive EBS/SSD Elasticsearch nodes!

---

## 1. What Is Loki?
**Loki** solves the biggest pain point of ELK (Elasticsearch's huge JVM RAM usage and full-text index cost) by indexing only small metadata labels (`namespace`, `pod`, `app`) and storing raw compressed log chunks in S3/GCS/Blob.

---

## 2. How Does It Work?
1. **Agents (Alloy / Promtail):** Run as a `DaemonSet` on every K8s node, shipping `/var/log/pods/*.log` to Loki.
2. **LogQL:** Query logs in Grafana like `{namespace="prod", app="node-api"} |= "error" | json`.
3. **Metric Extraction:** Count errors directly from logs (`rate({app="node-api"} |= "500" [5m])`) and alert in Grafana.

---

## 3. How It Is Used in Real-World Production Apps
* **Kubernetes Centralized Logging:** Paired with **Grafana + Prometheus** (`kube-prometheus-stack` + `loki-distributed`) so engineers correlate metrics and Pod logs in one screen—even after crashed Pods are deleted.

---

## 4. What Is the Cost?
* **Loki OSS (Self-Hosted):** **`$0.00` software license** + cheap S3/GCS/Blob object storage (`~$2–$10/mo` for typical clusters).
