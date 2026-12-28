# Linux Environment Variables (`export`, `PATH` & `env`)

## Short Summary (TL;DR)
* **What it is:** Key-value strings inherited by every child process in Linux to pass configuration, paths, locale settings, and runtime flags without hardcoding them in binaries.
* **How it works:** View with `env`/`printenv`, define for the current shell with `VAR=val`, expose to child processes with `export VAR=val`, and persist via shell profiles or systemd `EnvironmentFile=`.
* **Real-world production use:** Configuring `PATH`, `JAVA_HOME`, `NODE_ENV=production`, `AWS_REGION`, HTTP proxies (`HTTPS_PROXY`), and injecting non-secret config into apps and CI runners.
* **Cost:** **`$0.00` (Free — built into Linux)**.

---

## 1. What Are Linux Environment Variables?
Environment variables follow the **12-Factor App** pattern: separate runtime configuration from application code so the same binary runs in `dev`, `staging`, and `prod`.

---

## 2. How Does It Work?
1. **Shell vs Env Var:** `FOO=bar` is shell-local; `export FOO=bar` makes it visible to child commands. `unset FOO` removes it.
2. **Key Built-ins:** `PATH` (executable lookup order), `HOME`, `USER`, `PWD`, `SHELL`, `LANG`/`LC_ALL`, `TZ`.
3. **Inspect Running Process:** `tr '\0' '\n' < /proc/<pid>/environ` shows exact env vars a live process started with (requires owner/root).
4. **Security Caveat:** Avoid storing long-lived secrets in globally readable profiles (`/etc/profile`) or shell history—prefer Secrets Manager/Vault/tmpfs files.

---

## 3. How It Is Used in Real-World Production Apps
* **Systemd & Containers:** Pass env vars via `EnvironmentFile=/run/app.env` (`chmod 600`) or Kubernetes `ConfigMap`/`Secret` injections.

---

## 4. What Is the Cost?
* **`$0.00` (Free — built into Linux)**.
