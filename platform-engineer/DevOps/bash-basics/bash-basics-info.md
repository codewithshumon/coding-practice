# Bash Basics (Shebang, Quoting & Script Hygiene)

## Short Summary (TL;DR)
* **What it is:** **Bash (Bourne-Again SHell)** is the default scripting shell on most Linux servers and CI/CD runners for orchestrating commands, files, and pipelines.
* **How it works:** Scripts start with `#!/usr/bin/env bash`, execute line by line using POSIX/Bash builtins and external CLI tools, and should be marked executable (`chmod +x script.sh`).
* **Real-world production use:** Docker entrypoints, EC2 user-data bootstraps, CI helper steps, backup scripts, and quick operational wrappers.
* **Cost:** **`$0.00` (Free & Open Source)**.

---

## 1. What Are Bash Basics?
Bash excels at gluing existing CLI utilities together cleanly. When logic gets deeply nested or requires complex data structures, switch to Python or Go.

---

## 2. How Does It Work?
1. **Shebang & Strict Mode:** Start scripts with `#!/usr/bin/env bash` and `set -euo pipefail`.
2. **Always Quote Variables:** Write `"$var"` (never bare `$var`) to prevent word splitting and globbing bugs on paths with spaces.
3. **Command Substitution:** Use `$(command)` instead of legacy backticks; use `[[ ... ]]` instead of `[ ... ]` for safer tests.
4. **Linting:** Run `shellcheck script.sh` in CI to catch quoting and portability bugs automatically.

---

## 3. How It Is Used in Real-World Production Apps
* **Clean Entrypoints:** Keep container `entrypoint.sh` scripts tiny and end with `exec "$@"` so the app inherits `PID 1` and receives `SIGTERM`.

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
