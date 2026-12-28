# Kubernetes Jobs & CronJobs (Batch & Scheduled Tasks)

## Short Summary (TL;DR)
* **What it is:** Controllers for **run-to-completion batch tasks (`Job`)** and **time-scheduled recurring tasks (`CronJob`)**—unlike Deployments, they expect Pods to exit `0` cleanly and stop.
* **How it works:** `Job` tracks `completions`, `parallelism`, `backoffLimit` (retries), and `activeDeadlineSeconds` (timeout); `CronJob` triggers Jobs on a UTC 5-field cron schedule.
* **Real-world production use:** Database schema migrations, nightly S3 backups, ETL pipelines, certificate/secret checks, report generation, and cleanup tasks.
* **Cost:** **`$0.00` (Free)**; billed only for short-lived compute while running!

---

## 1. Jobs & CronJobs vs Deployments
A Deployment treats `Exit 0` as a crash and restarts forever (`CrashLoopBackOff`); a Job celebrates `Exit 0` as **Complete**!

---

## 2. How Does It Work?
1. **Must-Set Safety Fields:**
   * `restartPolicy: OnFailure` (or `Never`)
   * `backoffLimit: 3` (don't retry forever!)
   * `ttlSecondsAfterFinished: 86400` (auto-clean old completed Pods so etcd stays tidy)
   * `concurrencyPolicy: Forbid` on CronJobs (prevents overlapping runs!)
   * `timeZone: "Etc/UTC"` (explicit timezone)
2. **Idempotency:** Jobs guarantee *at-least-once* execution—make migration/ETL scripts idempotent!

---

## 3. How It Is Used in Real-World Production Apps
* **Pre-Sync Migrations:** Argo CD `PreSync` / Helm pre-upgrade hooks run a DB migration `Job` before deploying the new API version.

---

## 4. What Is the Cost?
* **`$0.00` (Pay only for execution seconds)**.
