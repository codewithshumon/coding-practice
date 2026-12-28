# Bash Variables & Loops (`for`, `while`, Arrays & Defaults)

## Short Summary (TL;DR)
* **What it is:** Core Bash constructs for storing dynamic values, providing safe default parameters, iterating over lists/files/lines, and retrying flaky commands.
* **How it works:** Assign without spaces (`APP="api"`), expand safely (`"${APP}"`, `${ENV:-dev}`), store collections in arrays, and iterate using `for`, `while IFS= read -r`, or C-style counters.
* **Real-world production use:** Looping over AWS regions/K8s namespaces, processing CSV/log lines safely, retrying health checks with bounded loops, and validating required env vars (`${VAR:?missing}`).
* **Cost:** **`$0.00` (Free — built into Bash)**.

---

## 1. What Are Variables & Loops in Bash?
They let a single short script handle 1 or 1,000 servers, files, or API endpoints consistently.

---

## 2. How Does It Work?
1. **Safe Parameter Expansion:** `${ENV:-staging}` (default if unset/empty), `${TOKEN:?TOKEN is required}` (fail immediately with message), `${file%.tar.gz}` (strip suffix).
2. **Arrays:** `SERVICES=(api worker web)` → loop safely with `for svc in "${SERVICES[@]}"; do ...; done`.
3. **Read Lines Safely:** `while IFS= read -r line; do echo "$line"; done < file.txt` (never use `for line in $(cat file)` — breaks on spaces!).
4. **Retry Pattern:** Bounded `for i in {1..5}; do cmd && break; sleep 2; done`.

---

## 3. How It Is Used in Real-World Production Apps
* **Multi-Env / Multi-Region Ops:** Safely iterate across `environments=("dev" "staging" "prod")` with strict quoting and dry-run flags.

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
