# Linux Kernel Basics (Syscalls, Namespaces, cgroups & `sysctl`)

## Short Summary (TL;DR)
* **What it is:** The core OS component sitting between hardware and user-space apps—managing CPU scheduling, memory, filesystems, networking, security, and **container isolation**.
* **How it works:** Apps request services via **system calls (syscalls)**; **namespaces** isolate processes (PID/net/mount/user); **cgroups v2** enforce CPU/RAM/IO limits; **`sysctl`** tunes kernel parameters live via `/proc/sys/`.
* **Real-world production use:** Understanding how Docker/Kubernetes actually isolate pods, tuning `vm.swappiness`, `net.core.somaxconn`, and `fs.file-max` on high-traffic servers, and reading `dmesg` for hardware/OOM events.
* **Cost:** **`$0.00` (Free & Open Source)**.

---

## 1. What Is the Linux Kernel?
Containers are not magic mini-VMs—they are ordinary Linux processes isolated and throttled directly by kernel features (namespaces + cgroups + seccomp).

---

## 2. How Does It Work?
1. **User Space vs Kernel Space:** Apps run unprivileged and invoke syscalls (`open`, `read`, `socket`, `clone`) traced with `strace`.
2. **Container Primitives:** **Namespaces** (`pid`, `net`, `mnt`, `uts`, `ipc`, `user`) control *what a process can see*; **cgroups v2** control *how much CPU/RAM/PIDs it can use*.
3. **Runtime Tuning (`sysctl`):** Inspect with `sysctl -a`, tune permanently via `/etc/sysctl.d/99-tuning.conf` and `sysctl --system` (e.g., `net.ipv4.ip_forward=1`, `fs.inotify.max_user_watches`).
4. **Modules & Versions:** `uname -r` (kernel version), `lsmod`/`modprobe` (loadable drivers like `overlay`, `br_netfilter`).

---

## 3. How It Is Used in Real-World Production Apps
* **Kubernetes Nodes & eBPF:** K8s node tuning adjusts `vm.overcommit_memory`, conntrack tables, and file descriptor limits; modern tools like **Cilium** run custom programs safely inside the kernel via **eBPF**.

---

## 4. What Is the Cost?
* **`$0.00` (Free & Open Source)**.
