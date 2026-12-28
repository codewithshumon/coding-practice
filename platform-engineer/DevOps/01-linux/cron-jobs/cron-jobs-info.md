# Linux `cron` Jobs (Scheduled Recurring Tasks)

## Short Summary (TL;DR)
* **What it is:** Linux's time-based job scheduler (`crond`) that runs scripts or commands automatically on minute/hour/day/month/weekday schedules.
* **How it works:** Entries use a 5-field expression (`min hour dom month dow command`) stored in per-user crontabs (`crontab -e`) or system files (`/etc/cron.d/`, `/etc/cron.daily/`).
* **Real-world production use:** Automated DB dumps, log rotation, cache cleanup, SSL renewal checks, and periodic health reports—often paired with `flock` to prevent overlapping runs.
* **Cost:** **`$0.00` (Free — built into Linux)**.

---

## 1. What Are `cron` Jobs?
`cron` runs repetitive maintenance tasks reliably in the background without human intervention.

---

## 2. How Does It Work?
1. **Syntax:** `*/15 * * * * /usr/local/bin/check.sh >> /var/log/check.log 2>&1` (every 15 min). Fields: `minute (0-59) hour (0-23) day-of-month (1-31) month (1-12) day-of-week (0-7)`.
2. **Pitfalls:** Cron runs with a minimal `PATH` and environment—always use **absolute paths** (`/usr/bin/python3`, `/opt/app/script.sh`) and redirect stdout/stderr to logs.
3. **Prevent Overlap:** Wrap jobs with `flock -n /tmp/backup.lock /opt/backup.sh`.
4. **Modern Alternatives:** **systemd timers** (better logging & missed-run handling), **Kubernetes CronJobs**, or **AWS EventBridge**.

---

## 3. How It Is Used in Real-World Production Apps
* **Alert on Silent Failure:** Always add a dead-man's-switch ping (e.g., Healthchecks.io / Prometheus push metric) so you know if a nightly backup cron stopped running.

---

## 4. What Is the Cost?
* **`$0.00` (Free — built into Linux)**.
