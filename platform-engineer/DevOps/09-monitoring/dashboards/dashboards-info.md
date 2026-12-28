# Observability Dashboards (USE, RED, Golden Signals & Hierarchy)

## Short Summary (TL;DR)
* **What it is:** Curated visual views (**Grafana**, CloudWatch, Datadog) displaying key service and infrastructure metrics so responders understand **system health in 5 seconds during an outage**.
* **How it works:** Organized **top-down by audience**: Executive/SLO overview → Service **RED** (**Rate, Errors, Duration**) → Infrastructure **USE** (**Utilization, Saturation, Errors**) → Deep-dive DB/JVM/Pods.
* **Real-world production use:** Provisioning dashboards **as code in Git** (Grafana JSON/Jsonnet/Terraform), linking panels directly to Loki logs, Tempo traces, and runbooks.
* **Cost:** **Grafana OSS is `$0.00` (Free)**.

---

## 1. RED vs USE Frameworks
* **RED (For Services/APIs):** **R**ate (RPS), **E**rrors (5xx %), **D**uration (p50/p95/p99 latency).
* **USE (For Hardware/Nodes/DBs):** **U**tilization (% busy), **S**aturation (queue length/throttling), **E**rrors (disk/net/OOM errors).

---

## 2. How Does It Work?
1. **Design Rules:**
   * Put **user-facing symptoms (RED + SLO)** at the very top—not 40 random CPU charts!
   * Use **template variables** (`$env`, `$cluster`, `$service`, `$namespace`) so 1 dashboard covers 50 microservices.
   * Keep units, thresholds, and colors consistent (green = OK, red = breaching SLO).
   * Add a **Deployment annotation line** on every chart so correlating spikes to fresh releases takes 1 second!
2. **Dashboards as Code:** Store Grafana JSONs in Git / ConfigMaps (never click-build irreplaceable snowflake dashboards!).

---

## 3. How It Is Used in Real-World Production Apps
* **5-Second Rule:** During an incident, every chart on a primary dashboard should answer a real triage question—delete vanity panels nobody checks!

---

## 4. What Is the Cost?
* **Grafana OSS:** **`$0.00` (Free)**.
