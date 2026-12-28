# Linux Logs & `journalctl` (`journald`, `/var/log` & `logrotate`)

## Short Summary (TL;DR)
* **What it is:** Linux's logging architecture combining structured binary logs managed by **`systemd-journald`** (`journalctl`) and traditional text logs under `/var/log/` rotated by **`logrotate`**.
* **How it works:** Services emit stdout/stderr or syslog messages; `journald` indexes them by unit, boot, timestamp, and priority so `journalctl` can slice/follow them efficiently.
* **Real-world production use:** Debugging crashed daemons (`journalctl -u nginx --since "15 min ago"`), inspecting previous boot crashes (`-b -1`), capping disk consumption (`SystemMaxUse`), and shipping logs to Loki/ELK/CloudWatch.
* **Cost:** **`$0.00` (Free — built into Linux)**.

---

## 1. What Are Linux Logs & `journalctl`?
Logs are the primary audit trail of OS boot events, kernel faults, auth attempts, and service crashes.

---

## 2. How Does It Work?
1. **Essential `journalctl` Flags:**
   * `journalctl -u app.service -f` (follow service logs live)
   * `journalctl -u app.service -p err --since today` (errors only)
   * `journalctl -k -b -1` (kernel logs from previous boot after crash)
   * `journalctl --disk-usage` / `--vacuum-size=500M` (reclaim disk)
2. **Classic `/var/log/`:** `auth.log`/`secure` (SSH/sudo), `syslog`/`messages`, `nginx/`, `dmesg` (kernel ring buffer).
3. **Rotation:** `logrotate` compresses and deletes old `/var/log/` files on schedule so disks never fill.

---

## 3. How It Is Used in Real-World Production Apps
* **Centralized Forwarding:** In fleets and K8s, never rely only on local disk—ship logs off-host with **Promtail/Alloy (Loki)**, **Fluent Bit**, or **CloudWatch Agent**.

---

## 4. What Is the Cost?
* **`$0.00` (Free — built into Linux)**.
