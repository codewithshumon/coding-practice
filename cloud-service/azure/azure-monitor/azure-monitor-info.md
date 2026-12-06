# Azure Monitor (Log Analytics, App Insights & Alerts)

## Short Summary (TL;DR)
* **What it is:** Azure's unified **monitoring, logging, APM tracing, and alerting** suite (the Azure equivalent of **AWS CloudWatch + X-Ray**), powered by **Log Analytics (KQL)**, **Azure Monitor Managed Prometheus**, and **Application Insights**.
* **How it works:** AKS, VMs, Postgres, and Application Gateway stream metrics and logs into a **Log Analytics Workspace**; engineers query logs with **KQL (Kusto Query Language)**, view traces in App Insights, and trigger **Alert Rules** $\rightarrow$ Action Groups (Slack/PagerDuty/Email).
* **Real-world production use:** Monitors AKS Pod/node health (Container Insights or Managed Prometheus + Managed Grafana), tracks end-to-end API latency/exceptions in Node/Python/Go, and fires on-call alerts on HTTP 5xx or high DB CPU.
* **Cost:** Platform metrics are free, **but Log Analytics ingestion (`~$2.30–$2.76/GB`) is expensive!** Always set retention (30 days) and filter noisy AKS debug logs, or use **Azure Monitor Managed Prometheus** + **Basic Logs** (`$0.50/GB`).

---

## 1. What Is Azure Monitor?
**Azure Monitor** is the central observability engine in Azure, consisting of **Metrics**, **Log Analytics Workspace** (queried with KQL), **Application Insights** (OpenTelemetry APM), and **Action Groups** (alerts).

---

## 2. How Does It Work?
1. **Log Analytics Workspace:** Central database storing AKS stdout logs, Activity Logs, and NSG/App Gateway logs (first 31 days retention included).
2. **KQL (Kusto Query Language):** Fast SQL-like query language (`ContainerLogV2 | where LogMessage contains "ERROR"`).
3. **Managed Prometheus + Grafana:** Native Azure-managed Prometheus & Grafana for AKS (much cheaper than full Container Insights log ingestion!).

---

## 3. How It Is Used in Real-World Production Apps
* **AKS Observability:** Use **Azure Monitor Managed Prometheus + Azure Managed Grafana** for metrics, and **Log Analytics (ContainerLogV2)** with Data Collection Rules (DCR) dropping `DEBUG`/`INFO` health-check spam.
* **FinOps & Budget Alerts:** Set Azure Cost Management Budget alerts + Azure Monitor 5xx/CPU alerts to Slack/Teams.

---

## 4. What Is the Cost?
* **First 5 GB/month per billing account:** **Free**.
* **Log Analytics Ingestion (Analytics Logs):** **`~$2.30–$2.76/GB`** (31 days retention included; extra retention `~$0.10–$0.12/GB-mo`).
* **Basic Logs (cheaper tier for verbose logs):** **`~$0.50/GB`** (8 days retention).
* **Metric Alerts:** `$0.10/rule/month`.
