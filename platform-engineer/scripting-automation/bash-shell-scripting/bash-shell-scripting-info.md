# Bash & Shell Scripting (`set -euo pipefail`, `jq`, `grep`, `awk`, `sed`)

## Short Summary (TL;DR)
* **What it is:** The universal **Linux/Unix command-line scripting language** used in Dockerfiles, CI/CD pipelines (`GitHub Actions`, `Jenkinsfile`), Kubernetes init/helper scripts, and server automation.
* **How it works:** Combines POSIX shell control flow (`if`, `for`, functions) with strict safety flags (`set -euo pipefail`) and Unix text/JSON processors (`grep -E`, `jq`, `yq`, `awk`, `sed`, `xargs`, `curl`) connected via pipes (`|`).
* **Real-world production use:** Writing idempotent bootstrap scripts (`setup-cluster.sh`), CI build/deploy steps, log filtering during incidents, and safe container entrypoint scripts (`exec "$@"` so `PID 1` receives `SIGTERM`!).
* **Cost:** **`$0.00` (Built into every Linux/macOS OS & CI runner)**.

---

## 1. Production Bash Safety Rules (Mandatory for DevOps)
1. **Always start scripts with `#!/usr/bin/env bash` + `set -euo pipefail`:**
   * `-e`: Exit immediately on any non-zero error.
   * `-u`: Error on unset variables (prevents `rm -rf $UNSET_DIR/` disasters!).
   * `-o pipefail`: Catch failures inside piped commands (`curl ... | bash`).
2. **Always quote variables (`"${VAR}"`)** to handle spaces and empty strings safely.
3. **Container Entrypoints:** Always use **`exec "$@"`** at the end of `entrypoint.sh` so your app (not Bash) becomes `PID 1` and handles graceful `SIGTERM` shutdowns!

---

## 2. Essential DevOps CLI Toolkit
* **`jq` / `yq`:** Parse/edit JSON and YAML cleanly in CI (`kubectl get ... -o json | jq ...`).
* **`grep -E` / `rg`:** Extended regex search across logs & configs.
* **`curl -fsSL`:** Fail on HTTP errors (`-f`), silent (`-s`), show errors (`-S`), follow redirects (`-L`).
* **`shellcheck`:** Static linter that catches Bash bugs before committing to Git!

---

## 3. What Is the Cost?
* **Bash, `jq`, `yq`, `shellcheck`:** **`$0.00` (Free & Open Source)**.
