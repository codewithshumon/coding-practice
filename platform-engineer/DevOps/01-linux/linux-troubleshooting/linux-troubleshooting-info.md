# Linux Troubleshooting (Systematic Server Triage Playbook)

## Short Summary (TL;DR)
* **What it is:** A repeatable, top-down methodology (including Brendan Gregg's **USE Method**: Utilization, Saturation, Errors) to diagnose slow, crashing, or unreachable Linux servers quickly.
* **How it works:** Check the first 60 seconds (`uptime`, `dmesg`, `vmstat`, `mpstat`, `pidstat`, `iostat`, `free`, `df`, `ss`, `journalctl`) before guessing or restarting services.
* **Real-world production use:** Pinpointing CPU saturation, I/O bottlenecks, memory leaks, full disks/inodes, runaway zombie/fork processes, bad DNS/routes, or permission failures during live outages.
* **Cost:** **`$0.00` (Free — built-in / `sysstat` tools)**.

---

## 1. Why a Systematic Playbook Matters
Restarting blindly destroys evidence and hides recurring bugs. Following a 60-second checklist isolates the bottleneck resource (CPU, RAM, Disk, Network, or App) with data.

---

## 2. How Does It Work? (60-Second Triage)
1. **Load & Kernel Events:** `uptime` (1/5/15m load avg vs `nproc`), `dmesg -T | tail -n 30` (OOM kills, disk errors, hardware faults).
2. **CPU & Memory:** `vmstat 1` (`r` runnable queue, `wa` disk I/O wait, `si/so` swap), `free -h` (`available`), `top`/`htop`/`pidstat 1`.
3. **Disk & Filesystems:** `iostat -xz 1` (`%util`, `await` latency), `df -h` & `df -i` (space & inodes), `lsof +L1` (deleted open files).
4. **Network & Services:** `ss -tulnp` (listening ports), `systemctl --failed`, `journalctl -xe -u <svc>`.
5. **Deep Dive:** `strace -p <pid>` (stuck syscalls) or `perf` (CPU flamegraphs).

---

## 3. How It Is Used in Real-World Production Apps
* **Mitigate First, Root-Cause Second:** Capture metrics/logs, restore user traffic (failover/scale/rollback), then debug the isolated unhealthy node calmly.

---

## 4. What Is the Cost?
* **`$0.00` (Free — built-in tools & `sysstat`)**.
