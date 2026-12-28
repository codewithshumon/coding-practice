# Idempotent Scripts (Safe Re-Runs Without Side Effects)

## Short Summary (TL;DR)
* **What it is:** A script whose outcome is **identical whether executed once or ten times**—no duplicate lines, crashed `already exists` errors, or corrupted state.
* **How it works:** Check current state *before* changing it (`mkdir -p`, `CREATE TABLE IF NOT EXISTS`, `kubectl apply`, upsert instead of append) and converge cleanly to the desired state.
* **Real-world production use:** Retry-safe CI/CD deploy pipelines, EC2 bootstrap scripts, DB migrations, cron tasks, and Ansible/Terraform workflows.
* **Cost:** **`$0.00` (Free — engineering principle)**.

---

## 1. What Is Idempotency?
Networks flake, CI jobs get retried, and servers restart mid-bootstrap. Non-idempotent scripts break on run #2; idempotent scripts heal safely.

---

## 2. How Does It Work?
1. **Idempotent Patterns:**
   * `mkdir -p /opt/app` (instead of `mkdir /opt/app`)
   * `ln -sfn target link` (atomic symlink overwrite)
   * `grep -qxF "$line" "$file" || echo "$line" >> "$file"` (avoid duplicate appends)
   * `kubectl apply -f` / `helm upgrade --install` (declarative converge)
2. **Anti-Patterns:** Blind `echo ... >> /etc/hosts`, `useradd` without checking `id`, or `DROP/CREATE` without guards.

---

## 3. How It Is Used in Real-World Production Apps
* **Confidence to Retry:** Every pipeline deploy and recovery script should be safe to re-run automatically when transient API/network failures hit.

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
