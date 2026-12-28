# Prometheus (Metrics, Alerting & Time-Series Monitoring)

## Short Summary (TL;DR)
* **What it is:** The CNCF Graduated open-source **time-series monitoring and alerting system**—the standard metrics engine for Kubernetes and cloud-native microservices.
* **How it works:** Periodically **scrapes (pulls)** HTTP `/metrics` endpoints from Kubernetes Pods, `kube-state-metrics`, and `node-exporter`, stores time-series data, evaluates **PromQL** queries + **Alertmanager** rules, and routes alerts to Slack/PagerDuty.
* **Real-world production use:** Installed via **`kube-prometheus-stack`** Helm chart in EKS/AKS/GKE to monitor Pod CPU/RAM/OOMKills, API request latency (RED metrics), HTTP 5xx rates, and trigger HPA/Argo Rollouts Canary gates.
* **Cost:** **`$0.00` (100% Free & Open Source, Apache-2.0)**; pay only for Kubernetes compute/EBS storage (far cheaper than Datadog/New Relic at high metric volume!).

---

## 1. What Is Prometheus?
**Prometheus** collects numeric time-series metrics (counters, gauges, histograms) and powers **Alertmanager** + **Grafana** dashboards across Kubernetes clusters.

---

## 2. How Does It Work?
1. **Pull Model + Service Discovery:** Automatically discovers Kubernetes Pods/Services via `ServiceMonitor` / `PodMonitor` CRDs.
2. **PromQL:** Powerful query language (e.g., `rate(http_requests_total{status=~"5.."}[5m])` for 5xx error rate, or `histogram_quantile(0.95, ...)` for p95 latency).
3. **Alertmanager:** Deduplicates, silences, and routes firing alerts to Slack, PagerDuty, or Opsgenie.

---

## 3. How It Is Used in Real-World Production Apps
* **Golden Signals & SLOs:** Tracks Latency, Traffic, Errors, and Saturation for `node-api`, `python-api`, `go-api`, PostgreSQL, Redis, and NGINX Ingress (`nginx-ingress-controller` metrics).

---

## 4. What Is the Cost?
* **Prometheus / Alertmanager / `kube-prometheus-stack`:** **`$0.00` (Free & Open Source)**.
