# SRE Practices (SLIs, SLOs, Error Budgets, Incident Response & Chaos Engineering)

## Short Summary (TL;DR)
* **What it is:** Site Reliability Engineering (SRE) discipline for running production reliably at scale—measuring user happiness with **SLIs/SLOs/Error Budgets**, handling outages via **Incident Command & Blameless Post-Mortems**, and proactively testing failures with **Chaos Engineering**.
* **How it works:** Teams define **SLIs** (e.g., `% of HTTP requests < 300ms and non-5xx`), set an **SLO** (`99.9%` over 30 days = `43.2 min` **Error Budget**), fire **Multi-Window Burn-Rate Alerts** to PagerDuty/Slack (eliminating noisy CPU alerts!), run structured SEV1/SEV2 incident response, and write **Blameless Post-Mortems** with concrete action items.
* **Real-world production use:** Prevents engineer on-call burnout, aligns Product & DevOps on release velocity (*"Error Budget exhausted? Freeze features and fix reliability!"*), and verifies resilience via Chaos Mesh / AWS Fault Injection Service.
* **Cost:** **SLOs, Post-Mortems, and Chaos Mesh/Litmus OSS are `$0.00` (Free)**; alerting/incident platforms (**PagerDuty, Opsgenie, Grafana OnCall**) range from `$0` (Grafana OnCall OSS) to `$19–$41/user/mo`.

---

## 1. SLIs, SLOs, SLAs & Error Budgets
* **SLI (Indicator):** Measured metric (e.g., `good_requests / total_requests`).
* **SLO (Objective):** Internal engineering target (e.g., `99.9%` availability over rolling 30 days).
* **Error Budget:** `100% - 99.9% = 0.1%` (~43 minutes of downtime/errors allowed per month). If Error Budget is healthy, ship fast; if burned, pause risky deploys and invest in reliability!
* **SLA (Agreement):** External legal contract with customers (stricter buffer than SLO, e.g., SLO `99.95%` to protect a `99.9%` SLA).

---

## 2. Incident Management & Blameless Post-Mortems
1. **Roles:** **Incident Commander (IC)** coordinates response, **Ops Lead** debugs/rolls back (`helm rollback` / `argo cd`), **Comms Lead** updates status page.
2. **Blameless Post-Mortem:** Focuses on *systemic root causes* ("why did CI allow a missing migration lock timeout?"), **never** blaming an individual human—producing concrete Jira tickets with owners and due dates.

---

## 3. Chaos Engineering
* **Test in Staging/GameDays:** Deliberately kill a Pod, simulate AZ failure, or inject 200 ms network latency (**Chaos Mesh / AWS FIS**) to prove HPA, PDBs, Multi-AZ RDS, and circuit breakers actually work before real outages happen!
