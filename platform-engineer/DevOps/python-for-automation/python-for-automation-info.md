# Python for Automation (`boto3`, `subprocess`, `pathlib` & CLIs)

## Short Summary (TL;DR)
* **What it is:** Using **Python 3** for DevOps automation whenever tasks outgrow Bash—handling APIs, JSON/YAML, cloud SDKs, concurrency, error handling, and unit testing cleanly.
* **How it works:** Combine standard library (`pathlib`, `json`, `subprocess`, `argparse`, `logging`) with trusted libraries (`requests`/`httpx`, `pyyaml`, **`boto3`** for AWS, `kubernetes` client) inside isolated virtualenvs (`uv` or `venv`).
* **Real-world production use:** AWS Lambda operational tasks, cloud cost/inventory audits, Slack/PagerDuty bots, config validators, and internal developer CLI tools.
* **Cost:** **`$0.00` (Free & Open Source)**.

---

## 1. When to Choose Python Over Bash
Rule of thumb: under ~50 lines of pure CLI chaining → **Bash**; APIs, nested dicts/lists, retries, complex logic, or tests → **Python** (or **Go** if you need a single static binary).

---

## 2. How Does It Work?
1. **Modern Env Management:** Use **`uv`** (fast) or `python3 -m venv .venv` with pinned `requirements.txt` / `pyproject.toml`.
2. **Core DevOps Libraries:** `boto3` (AWS), `requests`/`httpx` (REST APIs + timeouts), `pyyaml`/`ruamel.yaml` (YAML), `click`/`typer` (polished CLIs), `pytest` (testing).
3. **Subprocess Safety:** Call `subprocess.run(["kubectl", "get", "pods"], check=True, text=True)` with list args (never `shell=True` with untrusted input).

---

## 3. How It Is Used in Real-World Production Apps
* **Cloud Hygiene Bots:** Scheduled Lambdas using `boto3` to detect unattached EBS volumes, expiring certs, idle EC2s, or open `0.0.0.0/0` Security Groups and alert Slack.

---

## 4. What Is the Cost?
* **`$0.00` (Free & Open Source)**.
