# Scripting & Automation (Bash, Python, jq, YAML & Makefiles)

## Short Summary (TL;DR)
* **What it is:** Practical shell and scripting automation used in DevOps to glue tools together, process logs/configs, call APIs, and eliminate repetitive manual work.
* **How it works:** **Bash** handles OS tasks, pipes, flags, exit codes, and text processing (`grep`, `awk`, `sed`, `jq`); **Python** handles complex logic, REST APIs, YAML/JSON parsing, and cloud SDKs (`boto3`); **Makefiles** and **cron/systemd timers** standardize and schedule execution.
* **Real-world production use:** CI/CD helper scripts, automated backups, log parsers, deployment wrappers, idempotent bootstrap scripts, and `Makefile` task runners (`make build`, `make deploy`, `make test`).
* **Cost:** **`$0.00` (Free & Open Source)** — Bash, Python, `jq`, `yq`, `make`, and `shellcheck` are all free.

---

## 1. What Is Scripting & Automation?
Scripting turns repeatable operational commands into version-controlled, testable, and **idempotent** programs (running the script twice produces the same safe state without duplicating or breaking resources).

---

## 2. How Does It Work?
1. **Bash Foundations:** Variables, loops (`for`, `while`), conditionals (`if`/`case`), functions, arguments & flags (`$1`, `$@`, `getopts`), environment files (`.env`), and regex matching.
2. **Error Handling & Exit Codes:** Use `set -euo pipefail` so scripts fail fast on errors, unset variables, or broken pipes. Return non-zero exit codes on failure (`exit 1`) and log structured messages with timestamps.
3. **Data & Text Processing:** Parse JSON with `jq`, YAML with `yq`, and text streams with `grep`, `awk`, and `sed`.
4. **Python for Automation:** Use `requests`/`httpx` for calling APIs, `json`/`pyyaml` for config files, `argparse` for CLI flags, and `pytest` for unit tests.
5. **Scheduling & Task Runners:** Run recurring jobs via `cron` or `systemd` timers; organize common repo commands with `Makefiles`.
6. **Testing & Linting:** Lint shell scripts with `shellcheck`, test Bash with `bats`, and adopt an **automation mindset** (if you do a task manually twice, script it).

---

## 3. How It Is Used in Real-World Production Apps
* **CI/CD & Ops Automation:** Build/release wrappers in `Makefile`, pre-flight health checks in Bash, API-driven incident/Slack bots and cloud inventory scripts in Python.

---

## 4. What Is the Cost?
* **All core tools (Bash, Python, `jq`, `yq`, `make`, `shellcheck`, `bats`):** **`$0.00` (Free)**.
