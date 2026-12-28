# Linux Users & Groups (`useradd`, `sudo` & Service Accounts)

## Short Summary (TL;DR)
* **What it is:** The account and privilege model Linux uses to isolate humans, background services, and administrators via numeric **UIDs** and **GIDs**.
* **How it works:** Accounts live in `/etc/passwd`, password hashes in `/etc/shadow`, groups in `/etc/group`, and elevated command rules in `/etc/sudoers` (`visudo`).
* **Real-world production use:** Creating non-login service users (`useradd -r -s /usr/sbin/nologin app`) for NGINX/Node/PostgreSQL and scoping `sudo` access with audit trails instead of sharing `root`.
* **Cost:** **`$0.00` (Free — built into Linux)**.

---

## 1. What Are Users & Groups?
Every Linux process runs under a UID/GID; separating workloads by user limits the blast radius if one service is compromised.

---

## 2. How Does It Work?
1. **User Types:** `root` (`UID 0`), system/service users (`UID 1–999`, usually no shell), and regular human users (`UID >= 1000`).
2. **Core Commands:** `id`, `whoami`, `useradd -m -s /bin/bash`, `usermod -aG docker <user>`, `passwd`, `groupadd`, `su - <user>`, `sudo`.
3. **Sudoers Safety:** Always edit `/etc/sudoers` with `visudo` (or drop-ins under `/etc/sudoers.d/`) so syntax errors cannot lock you out.
4. **File Mapping:** Use `id -u` / `id -g` to match container UIDs to host bind-mount owners.

---

## 3. How It Is Used in Real-World Production Apps
* **Zero Shared Root:** Disable SSH root login, authenticate humans via named accounts + SSH keys or SSM, and run daemons as dedicated nologin accounts.

---

## 4. What Is the Cost?
* **`$0.00` (Free — built into Linux)**.
