# SLOs (Service Level Objectives — Reliability Targets)

## Short Summary (TL;DR)
* **What it is:** An **internal engineering target** declaring how reliably an SLI must perform over a rolling window (e.g., **`99.9%` of checkout requests succeed over 30 days**).
* **How it works:** Combines **SLI + Target % + Rolling Window** (commonly 28 or 30 days). Leaves intentional room for safe releases, experiments, and maintenance—**100% is almost never the right target!**
* **Real-world production use:** Driving **multi-window burn-rate alerts** (waking on-call only when reliability is genuinely draining!) and aligning product + engineering on shipping speed vs stability.
* **Cost:** **`$0.00` (Free — native in Grafana SLO / Sloth / OpenSLO)**.

---

## 1. Downtime Math ("The Nines") per 30 Days
| SLO | Allowed Downtime / 30d |
| :--- | :--- |
| **99%** | ~7.2 hours |
| **99.9%** | **~43.2 minutes** *(sweet spot for most SaaS!)* |
| **99.95%** | ~21.6 minutes |
| **99.99%** | ~4.3 minutes *(expensive HA + automation!)* |

---

## 2. How Does It Work?
1. **Never Aim for 100%:** Each extra "9" multiplies cloud & engineering cost ~5–10x, and your own users' Wi-Fi isn't 99.99%!
2. **OpenSLO / Sloth:** Define SLOs as YAML in Git; compile automatically into **Prometheus recording + burn-rate alerting rules**.
3. **Executive Alignment:** Track 30-day SLO attainment on one simple dashboard shared between engineering and product leadership.

---

## 3. How It Is Used in Real-World Production Apps
* **Dependency Budget Rule:** You cannot reliably offer a `99.99%` SLO if your cloud provider or payment gateway only guarantees `99.9%`!

---

## 4. What Is the Cost?
* **`$0.00` (Free — OSS tools like Sloth / Pyrra)**.
