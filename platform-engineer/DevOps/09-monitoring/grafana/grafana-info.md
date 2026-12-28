# Grafana (Unified Observability Dashboards & Alerting)

## Short Summary (TL;DR)
* **What it is:** The industry-standard open-source **visualization and observability dashboard platform**—connects to **Prometheus** (metrics), **Loki** (logs), **Tempo/Jaeger** (traces), **CloudWatch**, and **Elasticsearch** in one UI.
* **How it works:** Queries data sources in place (no data duplication!), renders real-time dashboards (p95 latency, Pod restarts, DB connections), supports **Dashboard-as-Code** via ConfigMaps/GitOps, and sends unified alerts.
* **Real-world production use:** Deployed via `kube-prometheus-stack` in Kubernetes as the single pane of glass for SRE/on-call engineers during incidents, cutting MTTR (Mean Time To Resolution) dramatically.
* **Cost:** **Self-Hosted Grafana OSS is `$0.00` (Free)**; **Grafana Cloud** has a free tier (10k metrics, 50 GB logs/mo) and paid Pro/Enterprise plans.

---

## 1. What Is Grafana?
**Grafana** turns raw Prometheus metrics, Loki logs, and OpenTelemetry traces into clear, actionable dashboards with click-to-correlate drilldowns (e.g., click a 5xx spike on a graph $\rightarrow$ jump straight to the matching error logs in Loki).

---

## 2. How Does It Work?
1. **Data Sources:** Prometheus, Loki, Tempo, Elasticsearch, CloudWatch, PostgreSQL.
2. **Provisioning as Code:** Store dashboard JSONs in Git/Helm ConfigMaps so dashboards are version-controlled and survive cluster rebuilds.

---

## 3. How It Is Used in Real-World Production Apps
* **LGTM Stack (Loki + Grafana + Tempo + Mimir/Prometheus):** Standard open-source observability stack in EKS/AKS/GKE—replacing expensive SaaS bills while keeping full data ownership.

---

## 4. What Is the Cost?
* **Grafana OSS (Self-Hosted):** **`$0.00` (Free)**.
* **Managed (AWS Managed Grafana / Grafana Cloud):** Free tier available; paid from `~$9/active user/mo` or usage-based.
