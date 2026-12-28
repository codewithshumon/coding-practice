# Error Budgets (Balancing Shipping Velocity & Stability)

## Short Summary (TL;DR)
* **What it is:** The allowable amount of unreliability inside an SLO window—**`Error Budget = 100% − SLO`** (for a `99.9%` 30-day SLO, your budget is **`0.1%` ≈ `43.2 minutes` of errors/downtime**).
* **How it works:** Tracks budget burn in real time. **Budget remaining > 0:** keep shipping features and experiments confidently. **Budget exhausted (≤ 0):** pause risky launches and prioritize reliability, tests, and tech debt!
* **Real-world production use:** Replacing endless political arguments between Product ("ship faster!") and SRE ("slow down!") with one objective, agreed-upon engineering policy.
* **Cost:** **`$0.00` (Free — SRE practice)**.

---

## 1. Why Error Budgets Are Pure Genius
Zero downtime forever freezes innovation. Error budgets explicitly **give permission to take safe risks**—while automatically triggering a reliability focus when users actually suffer!

---

## 2. How Does It Work?
1. **Burn Rate:** Burning `1x` = consuming 100% evenly over 30 days. Burning **`14.4x`** = exhausting 2% of your *entire month's* budget in just **1 hour** → **PAGE ON-CALL NOW!**
2. **Multi-Window Alerts:** Combine fast (`5m` + `1h` at `14.4x` → page) and slow (`6h` + `3d` at `1x` → ticket) burn rates to eliminate flaky false alarms!
3. **Error Budget Policy:** Write a 1-page doc signed by Engineering + Product stating exact actions when budget hits `0%` (feature freeze, postmortem action items, rollback hardening).

---

## 3. How It Is Used in Real-World Production Apps
* **Controlled Releases:** Healthy budgets allow frequent canary releases; depleted budgets shift sprints toward chaos testing, timeouts, and observability fixes.

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
