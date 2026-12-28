# Logging in Scripts (Structured Logs, Levels, `stderr` & Redaction)

## Short Summary (TL;DR)
* **What it is:** Emitting consistent, timestamped, severity-tagged (and optionally JSON) log lines from automation scripts so failures are easy to diagnose and parse in CI/cron/log aggregators.
* **How it works:** Write reusable `log_info`, `log_warn`, and `log_error` helpers sending UTC ISO-8601 timestamps to **`stderr` (`>&2`)** so structured data on `stdout` stays clean and pipeable.
* **Real-world production use:** Auditable deploy scripts, GitHub Actions annotations (`::error::`), JSON logs shipped to Loki/CloudWatch, and secret masking so tokens never leak into CI logs.
* **Cost:** **`$0.00` (Free)**.

---

## 1. Why Proper Script Logging Matters
Unmarked `echo "done"` or `echo "failed"` messages give zero context at 3 AM when a cron job fails inside a 500-line CI output.

---

## 2. How Does It Work?
1. **Bash Helper Pattern:**
   ```bash
   log() { printf '%s [%s] %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$1" "$2" >&2; }
   ```
2. **Separate Streams:** Human/debug logs → `stderr`; machine-readable result (IDs/JSON) → `stdout`.
3. **Python `logging` Module:** Use `logging.basicConfig(level=INFO)` (not `print()`) with structured JSON formatters (`structlog` / `python-json-logger`).
4. **Never Log Secrets:** Turn off `set -x` around commands touching tokens/passwords (or mask them first).

---

## 3. How It Is Used in Real-World Production Apps
* **Audit Trails:** Log *who* ran the script, target *environment*, artifact *SHA/tag*, start/end duration, and exact error context.

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
