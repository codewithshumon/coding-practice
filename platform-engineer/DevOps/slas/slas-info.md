# SLAs (Service Level Agreements — External Contracts & Penalties)

## Short Summary (TL;DR)
* **What it is:** A **legally binding external contract** between a service provider and its customers promising minimum reliability (e.g., `99.9%` monthly uptime) with financial remedies/credits if missed.
* **How it works:** Always set your **internal SLO strictly tighter than your external SLA** (e.g., **SLA = `99.9%`**, **internal SLO = `99.95%`**) so engineering reacts *before* breaching customer contracts!
* **Real-world production use:** Enterprise SaaS contracts, cloud vendor uptime commitments (AWS S3/Route 53/RDS), defining exact measurement rules, exclusions (scheduled maintenance), and credit tiers.
* **Cost:** **`$0.00` to define** — financial penalty exposure if breached!

---

## 1. SLI vs SLO vs SLA in One Line
* **SLI:** What you *measure* (real % good requests).
* **SLO:** What you *aim for* internally (`99.95%` — guides engineering).
* **SLA:** What you *promise customers* contractually (`99.9%` — triggers credits/legal risk).

---

## 2. How Does It Work?
1. **Safety Buffer:** Giving yourself an internal buffer lets you catch and fix regressions while still meeting the external SLA.
2. **Clear Contract Scope:** Define measurement window (calendar month), exclusions (DDoS, force majeure, customer bugs), credit claiming process, and max monthly credit cap.
3. **Engineers Design for SLOs:** Lawyers/Sales negotiate SLAs—SRE/DevOps engineer the architecture and error budgets to hit the stricter SLO.

---

## 3. How It Is Used in Real-World Production Apps
* **Public Status Pages:** Publish live uptime history transparently via Statuspage / BetterStack / Uptime Kuma.

---

## 4. What Is the Cost?
* **Business risk mitigation (no tool license required)**.
