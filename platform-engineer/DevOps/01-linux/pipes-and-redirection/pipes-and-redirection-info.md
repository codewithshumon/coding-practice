# Linux Pipes & I/O Redirection (`|`, `>`, `2>&1` & `tee`)

## Short Summary (TL;DR)
* **What it is:** Shell mechanics that connect command outputs to other commands' inputs (**pipes**) and direct **stdin (`0`), stdout (`1`), and stderr (`2`)** to files or devices.
* **How it works:** `|` pipes stdout of left command to stdin of right; `>` overwrites, `>>` appends, `2>` redirects errors, `2>&1` merges stderr into stdout, `<` feeds input, `<<EOF` creates heredocs, and `tee` writes to both screen and file.
* **Real-world production use:** Chaining CLI pipelines (`kubectl get pods | grep Error`), logging cron outputs cleanly (`>> /var/log/job.log 2>&1`), and generating config files via heredocs.
* **Cost:** **`$0.00` (Free — built into shells)**.

---

## 1. What Are Pipes & Redirection?
They implement the Unix philosophy: compose small single-purpose tools into powerful one-line workflows without creating temporary files.

---

## 2. How Does It Work?
1. **Standard Streams:** `0` = stdin, `1` = stdout, `2` = stderr.
2. **Common Operators:** `cmd > out.txt 2>&1` (capture all output), `cmd >/dev/null 2>&1` (discard), `cmd1 | tee out.txt | cmd2` (split stream), `cmd1 | xargs -r rm` (pass lines as args).
3. **Process Substitution & Pipefail:** `diff <(cmd1) <(cmd2)` compares outputs in memory; use `set -o pipefail` in Bash so a failure before `|` isn't silently masked.

---

## 3. How It Is Used in Real-World Production Apps
* **Safe Scripting & Cron Logging:** Redirect stderr separately or merge into structured log files; send script errors to `>&2` so callers can pipe clean JSON on stdout.

---

## 4. What Is the Cost?
* **`$0.00` (Free — built into Linux)**.
