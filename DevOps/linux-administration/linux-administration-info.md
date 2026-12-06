# Linux Administration (Production Server & Container Host Ops)

## Short Summary (TL;DR)
* **What it is:** Core Linux OS administration—managing processes (`systemd`), permissions/users, networking (`ss`, `ip`, `iptables`/`nftables`, DNS), storage (`df`, `lsblk`, `lvm`), security hardening (SSH, `ufw`, SELinux/AppArmor, `sysctl`), and troubleshooting live performance.
* **How it works:** Every Kubernetes worker node, Docker container, and cloud VM runs a Linux kernel (`Debian`, `Ubuntu`, `Amazon Linux`); understanding kernel namespaces, cgroups, OOM killer, file descriptors (`ulimit`), and `systemd` is essential when containers or nodes misbehave.
* **Real-world production use:** Diagnosing `OOMKilled` Pods, `Too many open files` (`ulimit -n`), disk-pressure `NodePressure` evictions, TLS/DNS failures (`dig`, `curl -v`, `openssl s_client`), and automating CIS Linux hardening with Ansible.
* **Cost:** **`$0.00` (Free & Open Source)** for Debian/Ubuntu/Rocky/Amazon Linux (RHEL subscriptions are paid for enterprise support).

---

## 1. What Is Linux Administration in DevOps?
Even in a serverless/Kubernetes world, **everything runs on Linux**. Senior DevOps Engineers don't SSH into production app servers daily, **but** they rely on deep Linux skills whenever debugging kernel, network, DNS, or disk incidents.

---

## 2. Core Production Skills & Commands
1. **Processes & `systemd`:** `systemctl status/restart`, `journalctl -u kubelet -f`, `ps aux`, `top`/`htop`, `kill -15` (`SIGTERM`) vs `-9` (`SIGKILL`).
2. **Networking & DNS:** `ss -tulpn` (listening ports), `ip a` / `ip r`, `dig` / `nslookup`, `curl -skv`, `tcpdump`, `nc -zv <host> <port>`.
3. **Disk & Memory:** `df -h`, `du -sh *`, `free -m`, `dmesg -T | grep -i oom` (checking Linux OOM killer), `lsof`.
4. **Security Hardening:** Non-root UIDs, `chmod`/`chown`, SSH key-only auth (`PermitRootLogin no`), `ufw`/`nftables`, unattended security upgrades.

---

## 3. How It Is Used in Real-World Production Apps
* **Debugging Kubernetes Node & Container Issues:** Understanding why `kubelet` evicted Pods (`DiskPressure`), why a Node.js container ignores `SIGTERM` if started via shell instead of `exec` form, or why `conntrack` table limits drop packets.

---

## 4. What Is the Cost?
* **Ubuntu / Debian / Amazon Linux / Rocky Linux:** **`$0.00` (Free)**.
* **Red Hat Enterprise Linux (RHEL):** Paid per-server support subscription.
