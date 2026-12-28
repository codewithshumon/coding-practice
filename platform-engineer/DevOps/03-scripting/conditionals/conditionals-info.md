# Bash Conditionals (`if`, `case`, File/String Tests & Logic)

## Short Summary (TL;DR)
* **What it is:** Branching logic in shell scripts (`if/elif/else`, `case`, `&&`, `||`) that makes decisions based on exit codes, string comparisons, numbers, or filesystem state.
* **How it works:** Evaluates the **exit status** of a test command—`0` is **true** and non-zero is **false**. Prefer `[[ ... ]]` in Bash for regex, globbing, and empty-string safety.
* **Real-world production use:** Checking required files/tools (`command -v jq`), branching deploy steps by environment (`case "$ENV" in prod)...`), and guarding destructive operations.
* **Cost:** **`$0.00` (Free — built into Bash)**.

---

## 1. What Are Conditionals?
Conditionals make automation safe by checking preconditions before modifying files, restarting services, or deploying to production.

---

## 2. How Does It Work?
1. **Test Operators:** Files (`-f` exists file, `-d` dir, `-s` non-empty, `-r/-w/-x`), Strings (`==`, `!=`, `-z` empty, `-n` non-empty, `=~` regex), Numbers (`-eq`, `-ne`, `-lt`, `-gt`).
2. **Clean `case` Blocks:** Ideal for matching subcommands (`start|stop|restart`) or environments (`dev|staging|prod`).
3. **Short-Circuiting:** `command -v helm >/dev/null || { echo "helm missing" >&2; exit 1; }`.

---

## 3. How It Is Used in Real-World Production Apps
* **Pre-Flight Checks:** Always assert required env vars, valid binaries, and current branch/account before running destructive migrations or deploys.

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
