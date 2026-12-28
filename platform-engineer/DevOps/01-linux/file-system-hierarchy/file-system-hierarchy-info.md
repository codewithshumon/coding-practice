# Linux File System Hierarchy (FHS)

## Short Summary (TL;DR)
* **What it is:** The standard directory layout of Linux systems defined by the **Filesystem Hierarchy Standard (FHS)**, starting from the single root `/`.
* **How it works:** Separates OS binaries (`/bin`, `/usr/bin`), config (`/etc`), variable runtime/logs (`/var`), devices (`/dev`), virtual kernel state (`/proc`, `/sys`), temp files (`/tmp`), and optional software (`/opt`).
* **Real-world production use:** Quickly locating app configs (`/etc/nginx`), logs (`/var/log`), systemd units (`/etc/systemd/system`), and deciding which mount points need separate disks (`/var`, `/home`, `/data`).
* **Cost:** **`$0.00` (Free — built into Linux)**.

---

## 1. What Is the Linux File System Hierarchy?
Unlike Windows drive letters (`C:\`, `D:\`), Linux mounts every disk and virtual filesystem into one unified tree rooted at `/`.

---

## 2. How Does It Work?
1. **System & Binaries:** `/bin` & `/usr/bin` (user commands), `/sbin` & `/usr/sbin` (admin tools), `/lib` (shared libraries), `/boot` (kernel & bootloader).
2. **Configuration & Data:** `/etc` (text config files), `/var/log` (logs), `/var/lib` (databases/Docker/containerd state), `/opt` (third-party apps), `/srv` (served site data).
3. **Runtime & Virtual:** `/tmp` (ephemeral scratch space), `/run` (PID files & sockets), `/dev` (block/char devices), `/proc` & `/sys` (live kernel/process metrics in memory).
4. **User Homes:** `/root` (root user) and `/home/<user>` (regular users).

---

## 3. How It Is Used in Real-World Production Apps
* **Disk Planning & Triage:** Separate `/var/log` or `/var/lib/docker` onto dedicated volumes so runaway logs cannot fill `/` and crash the server.

---

## 4. What Is the Cost?
* **`$0.00` (Free — core OS standard)**.
