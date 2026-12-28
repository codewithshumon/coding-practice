# Exit Codes (`0` vs Non-Zero, `$?` & Fail-Fast CI)

## Short Summary (TL;DR)
* **What it is:** The integer status (`0–255`) every Linux process and script returns to its parent shell/CI runner upon finishing.
* **How it works:** **`0` means success**; any non-zero (`1–255`) signals failure. Inspect the last command's status via `$?` (`set -e` exits immediately on non-zero).
* **Real-world production use:** Failing CI/CD pipelines immediately when tests, linters, or `terraform plan -detailed-exitcode` detect errors or drift, and returning meaningful codes to Kubernetes probes/systemd.
* **Cost:** **`$0.00` (Free — POSIX standard)**.

---

## 1. What Are Exit Codes?
Exit codes are the universal contract between CLI tools, shells, CI pipelines, cron monitors, and container orchestrators.

---

## 2. How Does It Work?
1. **Standard Meanings:** `0` = OK, `1` = general error, `2` = bad CLI usage, `126` = permission denied (not executable), `127` = command not found, `128 + N` = killed by signal `N` (`130` = Ctrl+C/`SIGINT`, **`137`** = `SIGKILL`/often **OOMKilled**, **`143`** = `SIGTERM`).
2. **Special Tool Codes:** `terraform plan -detailed-exitcode` returns `0` (no changes), `1` (error), `2` (changes pending — very useful in CI!).
3. **Never Swallow Errors:** Avoid blindly appending `|| true` in CI/CD scripts unless failure is genuinely optional.

---

## 3. How It Is Used in Real-World Production Apps
* **Instant K8s Diagnosis:** Seeing `Exit Code 137` on a crashed pod immediately points you to `OOMKilled` or forced `SIGKILL` after grace period expiry.

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
