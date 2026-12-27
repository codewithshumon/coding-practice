# Amazon EKS Observability Stack: Prometheus, Grafana & Loki (Step 10.2) Q&A

**Services:** Amazon EKS (`v1.37`), `kube-prometheus-stack` (Prometheus + Alertmanager + Grafana), Grafana Loki (`SingleBinary`), EBS `gp3`, Karpenter, Terraform (`enable_observability`)  
**Topic:** Metrics vs. Logs vs. Dashboards, Why `SingleBinary` Loki & `retention: 3d` Save Cost in Labs, How Karpenter Scales RAM Automatically, and Accessing Grafana Privately

---

## Q1: What does each tool inside `enable_observability = true` do?

### Short Summary

Together they form the classic open-source **LGTM-style Kubernetes observability stack** (much cheaper than Datadog or full CloudWatch Container Insights for EKS!):
* **Prometheus:** Scrapes **metrics** (numbers over time — CPU, RAM, Pod restarts, HTTP `5xx` rate, latency, disk usage).
* **Alertmanager:** Sends **alerts** (Slack, email, PagerDuty) when a Prometheus rule fires (e.g., `PodCrashLooping`, `HighErrorRate`).
* **Loki:** Collects and indexes **logs** (text lines from containers — NestJS errors, Go dialer logs, Next.js SSR logs) cheaply without Elasticsearch's huge RAM bill!
* **Grafana:** Single **dashboard UI** querying *both* Prometheus (metrics) and Loki (logs) side by side!

---

### Detailed Explanation

#### 1. Metrics vs. Logs vs. Dashboards

| Tool | Data Type | Example Question It Answers |
|---|---|---|
| **Prometheus** | **Metrics** (time-series numbers) | *"Did backend CPU or HTTP `5xx` rate spike at 3:40 PM?"* |
| **Loki** | **Logs** (text lines, label-indexed!) | *"What exact stack trace did `backend` print at 3:40 PM?"* |
| **Alertmanager** | **Alerts** (routing & silencing) | *"Page me on Slack if `db` is disconnected for > 2 minutes!"* |
| **Grafana** | **Visual Dashboards** | *"Show me nodes, Pods, traffic, errors & logs on 1 screen."* |

#### 2. Why We Configured `retention = 3d` and `deploymentMode = SingleBinary`

* **`prometheus.prometheusSpec.retention = "3d"`:** Keeps only 3 days of metrics on EBS `gp3` (production typically keeps `15d`–`30d` or pushes long-term metrics to **Amazon Managed Prometheus / Thanos / Mimir** on S3).
* **Loki `deploymentMode = "SingleBinary"` (`replicas = 1`):** Runs all Loki components in **1 lightweight Pod** instead of 6–10 microservices — perfect for labs and small clusters!

#### 3. RAM Sizing & Karpenter Interaction

* Running `kube-prometheus-stack` + `loki` on top of Jenkins + VoiceSeek + core add-ons pushes memory past `2 × c7i-flex.large` (`8 GiB` total).
* Because **Karpenter `NodePool/voiceseek-apps` is live**, it automatically detects `Pending` monitoring Pods and launches an extra **`c7i-flex.large` / `m7i-flex.large`** node in ~30–45 seconds — and removes it automatically when you flip `enable_observability = false`!

### Common Gotchas & Interview Takeaways

* **Prometheus + Loki storage cleanup:** Both request PersistentVolumes from our default **`gp3` StorageClass** (KMS-encrypted!). Remember in teardown (`step-07`) to run `kubectl delete pvc --all -A` *before* `terraform destroy` so those EBS volumes delete cleanly with zero leftovers.
* **Access Grafana privately with zero extra ALB cost:**
  ```bash
  kubectl port-forward -n monitoring svc/kube-prometheus-stack-grafana 3001:80
  ```
  Then open **`http://localhost:3001`** (`admin` / password from `kubectl get secret -n monitoring kube-prometheus-stack-grafana -o jsonpath='{.data.admin-password}' | base64 -d; echo`).
* **Loki needs a log shipper (e.g., Grafana Alloy / Promtail):** `loki` is the **log database** — to automatically stream container stdout logs into Loki, pair it with **Promtail** or **Grafana Alloy** (DaemonSet).
* **Watch Prometheus `Pending` PVCs:** Because `gp3` uses `WaitForFirstConsumer`, PVCs stay `Pending` for a few seconds until the Pod is scheduled onto a node (in the same AZ!).

---

## Q2: What does every single line of the Prometheus + Grafana + Loki install command do?

### Short Summary

It flips `enable_observability = true` in `terraform.tfvars`, registers the official `prometheus-community` and `grafana` Helm repos, installs `kube-prometheus-stack` (Prometheus + Alertmanager + Grafana, `3d` retention) and lightweight `loki` (`SingleBinary`, 1 replica) into the `monitoring` namespace with `--disable-openapi-validation`, and checks both Pods and Karpenter nodes.

---

### Detailed Explanation

```bash
sed -i 's/enable_observability = false/enable_observability = true/' terraform.tfvars
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo add grafana https://grafana.github.io/helm-charts
helm repo update prometheus-community grafana
helm upgrade --install kube-prometheus-stack prometheus-community/kube-prometheus-stack \
  -n monitoring --create-namespace \
  --set prometheus.prometheusSpec.retention=3d \
  --disable-openapi-validation --timeout 10m --wait
helm upgrade --install loki grafana/loki \
  -n monitoring \
  --set deploymentMode=SingleBinary \
  --set singleBinary.replicas=1 \
  --disable-openapi-validation --timeout 10m --wait
kubectl get pods -n monitoring
kubectl get nodeclaims,nodes
```

| Line / Flag | Exact Meaning | Why It Matters |
|---|---|---|
| **`sed -i 's/enable_observability = false/...true/' terraform.tfvars`** | Keeps `terraform.tfvars` aligned with the cluster. | Matches desired IaC state. |
| **`helm repo add` + `helm repo update prometheus-community grafana`** | Registers and refreshes only those 2 official Helm repos. | Faster than refreshing every repo on slow Wi-Fi. |
| **`kube-prometheus-stack`** | All-in-one bundle: **Prometheus** + **Alertmanager** + **Grafana** + node/kube-state exporters + pre-built Kubernetes dashboards! | Saves hours of manual wiring. |
| **`--set prometheus.prometheusSpec.retention=3d`** | Auto-deletes metrics older than 3 days. | Controls EBS `gp3` disk usage & lab cost. |
| **`loki` + `deploymentMode=SingleBinary` + `singleBinary.replicas=1`** | Runs Loki in 1 compact Pod instead of 6–10 microservices. | Much lower RAM & CPU for labs/small clusters. |
| **`--disable-openapi-validation --timeout 10m --wait`** | Skips large OpenAPI schema download and blocks until all Pods are `Ready`. | Prevents Wi-Fi `Client.Timeout` / `connection reset by peer`. |
| **`kubectl get nodeclaims,nodes`** | Shows whether **Karpenter** automatically launched an extra EC2 node (`c7i-flex.large` / `m7i-flex.large`) to fit the monitoring Pods! | Live proof of elastic autoscaling under real RAM pressure! |

---

## Q3: Why did Grafana show `"If you're seeing this Grafana has failed to load its application files"`?

### Short Summary

Grafana itself was **100% healthy (`3/3 Running`)**! The exact cause appeared right in the `kubectl port-forward` terminal: **`Error creating forwarding stream ... Timeout occurred localPort=3001 remotePort=3000`**. Chrome opens many parallel connections to download Grafana's large JS bundles, and over a slower home Wi-Fi tunnel through the EKS API server, one bundle stream timed out — triggering Grafana's fallback error page.

---

### Detailed Explanation

* **Why Prometheus loaded cleanly while Grafana failed:** Prometheus's UI is lightweight HTML/JS, while Grafana ships much larger frontend JS bundles. When one chunk fails over `kubectl port-forward`, Grafana displays that fallback message.
* **Quick Fixes:**
  1. Press **`Ctrl + Shift + R`** (hard refresh) or restart `kubectl port-forward` cleanly.
  2. Port-forward **one app at a time** so multiple browser tabs don't compete for tunnel bandwidth.
  3. **In real production:** Expose Grafana via an **HTTPS ALB `Ingress`** (behind SSO/VPN/IP allowlist) instead of `kubectl port-forward` — zero dropped streams and fast parallel loading!

---

## Q4: What do we actually do with Prometheus (`localhost:9090`), and what is Grafana's real-world use case?

### Short Summary

* **Prometheus** is the **metrics engine & database** — you use its UI to **verify scrape targets are `UP`**, **debug alerts**, and run **PromQL queries** (raw numbers).
* **Grafana** is the **dashboard & visualization layer** — it turns Prometheus metrics + Loki logs into **easy human charts** on one screen so engineers spot problems in 5 seconds instead of writing raw PromQL!

---

### Detailed Explanation

#### 1. Useful PromQL Queries to Try in Prometheus (`http://localhost:9090/query`)

| Query | What It Shows |
|---|---|
| `up` | Every scrape target (`1` = healthy, `0` = down!) |
| `sum(kube_pod_status_phase{phase="Running"}) by (namespace)` | Running Pods per namespace (`voiceseek-prod`, `jenkins`, `argocd`, `monitoring`) |
| `sum(rate(container_cpu_usage_seconds_total[5m])) by (pod)` | Top CPU-using Pods over the last 5 minutes |
| `kube_pod_container_status_restarts_total > 0` | Any container that crashed/restarted |
| `node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes * 100` | Free RAM % on each EKS worker node |

#### 2. Real-World Use Cases for Grafana

* **Cluster health at a glance:** CPU, RAM, disk, and Pod count per node/namespace (`Kubernetes / Compute Resources / Cluster`).
* **Incident troubleshooting:** Correlate a spike in HTTP `5xx` errors (Prometheus) directly with exact NestJS/Go stack traces (Loki) on the same timeline!
* **Capacity & FinOps planning:** Spot over-provisioned Pods (wasting AWS money) or nodes running near 90% RAM (needing Karpenter/larger instance types).
* **Executive / SLA reporting:** Show uptime, latency (`p95`/`p99`), and error budgets clearly to the whole team.


