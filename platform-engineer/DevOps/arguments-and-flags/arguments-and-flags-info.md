# Arguments & Flags (Positional Params, `getopts` & `--help`)

## Short Summary (TL;DR)
* **What it is:** Passing runtime inputs and options (`--env prod --dry-run`) into scripts so one script works safely across environments instead of hardcoding values.
* **How it works:** Read positional parameters (`$1`, `$2`, `$#`, `"$@"`) and parse flags cleanly using Bash's `getopts` (short flags `-e`) or a `while [[ $# -gt 0 ]]` loop (long flags `--env`).
* **Real-world production use:** Building ergonomic ops CLIs with `--dry-run`, `--env`, `--verbose`, and `-h|--help` usage docs that validate inputs before acting.
* **Cost:** **`$0.00` (Free — built into Bash / Python `argparse`)**.

---

## 1. Why Arguments & Flags Matter
Hardcoded variables force engineers to edit scripts before every run (huge risk of human error). Flags make scripts self-documenting, safe, and CI-friendly.

---

## 2. How Does It Work?
1. **Positional Variables:** `$0` (script name), `$1..$N` (args), `$#` (count), **`"$@"`** (all args preserving spaces).
2. **Long-Flag Loop:** Match `case "$1" in -e|--env) ENV="$2"; shift 2 ;; --dry-run) DRY_RUN=1; shift ;; -h|--help) usage; exit 0 ;; esac`.
3. **Always Support `--dry-run`:** Print mutating commands before running them when a flag targets production infrastructure.

---

## 3. How It Is Used in Real-World Production Apps
* **Upgrade Threshold:** Once a script needs complex subcommands, nested flags, or JSON output, switch to Python (`argparse`/`click`/`typer`) or Go (`cobra`).

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
