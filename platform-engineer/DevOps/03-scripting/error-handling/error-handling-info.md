# Script Error Handling (`set -euo pipefail`, `trap` & Cleanup)

## Short Summary (TL;DR)
* **What it is:** Defensive scripting practices that catch failures immediately, report clear error context, and clean up temporary files/locks even when a script crashes or gets interrupted.
* **How it works:** **`set -e`** exits on error, **`-u`** catches unset variables, **`-o pipefail`** catches pipe errors, and **`trap cleanup EXIT INT TERM`** guarantees cleanup runs on exit.
* **Real-world production use:** Preventing half-finished deployments, leaked `/tmp` secrets, stuck lockfiles, or silent `rm -rf "/$UNSET_VAR/"` disasters.
* **Cost:** **`$0.00` (Free — built into Bash)**.

---

## 1. Why Error Handling Is Non-Negotiable
By default, Bash keeps marching blindly after a failed command or expands an undefined variable to an empty string—turning minor typos into catastrophic production bugs.

---

## 2. How Does It Work?
1. **Strict Header:** Always open Bash scripts with `set -euo pipefail`.
2. **Trap Cleanup:**
   ```bash
   tmpfile="$(mktemp)"
   trap 'rm -f "$tmpfile"' EXIT INT TERM
   ```
3. **Helpful Failure Line:** `trap 'echo "ERROR at line $LINENO (exit $?)" >&2' ERR` prints the exact failing line immediately.
4. **Python Equivalent:** Catch specific exceptions (never bare `except:`), use `with` context managers, and call `response.raise_for_status()`.

---

## 3. How It Is Used in Real-World Production Apps
* **Safe Temp Secrets:** Write fetched tokens to `mktemp` under `/dev/shm` (`chmod 600`) with an `EXIT` trap so credentials vanish even on Ctrl+C.

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
