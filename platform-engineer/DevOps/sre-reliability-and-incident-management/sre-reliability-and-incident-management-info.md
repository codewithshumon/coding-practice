# SRE, Reliability & Incident Management (SLIs, SLOs, On-Call & Chaos)

## Short Summary (TL;DR)
* **What it is:** The **Site Reliability Engineering (SRE)** practices that measure user-facing reliability, manage production outages calmly, and balance feature velocity against stability.
* **How it works:** Define measurable **SLIs** (indicators), target **SLOs** (objectives), and contractual **SLAs** (agreements); use **error budgets** to decide when to ship vs stabilize; run **uptime checks**, **on-call rotations**, structured **incident response**, blameless **postmortems**, **capacity planning**, and **chaos engineering**.
* **Real-world production use:** Setting a 99.9% availability SLO with burn-rate alerts, paging on-call engineers only on user-impacting issues, running blameless postmortems with action items, and testing failover before real outages hit.
* **Cost:** Core practices are **`$0.00` (Free)**; SaaS on-call/uptime tools offer free tiers or per-seat pricing.

---

## 1. What Are SRE & Incident Management?
Monitoring shows *what* is happening; SRE defines *what reliability matters to users* and establishes clear processes for preventing, handling, and learning from failures.

---

## 2. How Does It Work?
1. **SLIs, SLOs & SLAs:**
   * **SLI (Indicator):** Measured metric (e.g., % of HTTP requests returning `< 500` in `< 300ms`).
   * **SLO (Objective):** Internal target (e.g., `99.9%` over 30 days).
   * **SLA (Agreement):** Customer-facing contract with penalties (stricter buffer inside SLO).
2. **Error Budgets:** `100% - SLO` (e.g., `0.1%` ≈ `43.2 min/month` downtime). If the budget is healthy, ship faster; if exhausted, freeze risky launches and fix reliability.
3. **Uptime Checks & Capacity Planning:** Synthetic probes verify external availability from multiple regions; historical load/traffic trends drive **capacity planning** before peak events.
4. **On-Call, Incident Response & Postmortems:** Clear **on-call** rotations, Incident Commander roles, comms channels, mitigation-first triage, and **blameless postmortems** documenting root cause, timeline, and preventive action items.
5. **Chaos Engineering:** Intentionally inject controlled failures (kill a pod, add latency, drop an AZ) in staging/prod to verify resilience and auto-healing.

---

## 3. How It Is Used in Real-World Production Apps
* **Burn-Rate Alerting:** Instead of paging on every CPU spike, page on-call when an SLO error budget is burning fast enough to break reliability within hours.

---

## 4. What Is the Cost?
* **SRE Methodology:** **`$0.00` (Free)**.
* **Tools (Grafana OnCall OSS, Uptime Kuma, Chaos Mesh/Litmus):** Free open-source options available; commercial SaaS (PagerDuty, Datadog) billed per seat/check.
