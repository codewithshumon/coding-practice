# Bash Functions (Modularity, `local` Scope & Return Values)

## Short Summary (TL;DR)
* **What it is:** Reusable named blocks inside shell scripts that reduce duplication, clarify intent, and organize complex automation into readable steps.
* **How it works:** Define `deploy_service() { local env="$1"; ... }`. Use `local` so variables don't leak globally, return status codes (`0–255`), and print data outputs to stdout.
* **Real-world production use:** Structuring ops scripts with `log()`, `require_cmd()`, `retry()`, and `main "$@"` — enabling clean sourcing and unit testing.
* **Cost:** **`$0.00` (Free — built into Bash)**.

---

## 1. Why Use Functions in Scripts?
Long monolithic scripts are hard to read and debug. Functions keep logic modular, self-documenting, and easy to reuse across scripts.

---

## 2. How Does It Work?
1. **Scoping:** Always declare function variables with `local` (default variables in Bash are global and cause sneaky overwrites!).
2. **Returning Data vs Status:** Use `return 0/1` for success/failure status; `echo` values to stdout to capture with `result="$(get_version)"` (send logs to `>&2`).
3. **`main "$@"` Pattern:** Wrap top-level logic in `main()` and call `main "$@"` at the bottom so functions can be read top-down cleanly.

---

## 3. How It Is Used in Real-World Production Apps
* **Shared CI Helpers:** Keep reusable Bash helper libraries (`scripts/lib/log.sh`) sourced by multiple deploy and verification scripts.

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
