# Scheduling Scripts (`cron`, systemd Timers, K8s CronJobs & EventBridge)

## Short Summary (TL;DR)
* **What it is:** Running automation scripts reliably on fixed intervals or calendar schedules—without keeping a human or terminal awake.
* **How it works:** Pick the scheduler matching your runtime: **`cron`** (simple VMs), **`systemd timers`** (modern Linux hosts), **Kubernetes `CronJob`** (clusters), **GitHub Actions `schedule:`** (repo jobs), or **AWS EventBridge Scheduler** (serverless).
* **Real-world production use:** Nightly backups, SSL checks, cache warmers, stale resource cleanup, billing reports, and synthetic smoke checks.
* **Cost:** **Local/`cron`/`systemd`/K8s CronJobs are `$0.00`**; EventBridge includes 14M free invocations/mo.

---

## 1. Choosing the Right Scheduler
Match the scheduler to your platform so you inherit retries, logs, locking, and failure alerts automatically.

---

## 2. How Does It Work?
1. **Comparison:**
   * **`cron`:** Minimal, everywhere; lacks built-in retries/overlap lock (add `flock`) or rich logs.
   * **`systemd` timer:** Better logging (`journalctl`), jitter (`RandomizedDelaySec`), missed-run catchup (`Persistent=true`).
   * **K8s `CronJob`:** `concurrencyPolicy: Forbid`, `successfulJobsHistoryLimit`, pod isolation.
   * **EventBridge + Lambda:** Serverless, zero idle servers, retries + DLQ.
2. **Timezone Clarity:** Always schedule in **UTC** to avoid daylight-saving bugs (skipped or double runs).

---

## 3. How It Is Used in Real-World Production Apps
* **Always Monitor Missed Runs:** Emit a metric or heartbeat ping after *success*—otherwise a silently broken nightly backup goes unnoticed until you need to restore.

---

## 4. What Is the Cost?
* **OS / K8s schedulers:** **`$0.00`**; EventBridge Scheduler: free up to 14M/mo.
