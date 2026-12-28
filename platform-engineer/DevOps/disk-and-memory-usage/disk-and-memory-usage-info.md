# Disk & Memory Usage (`df`, `du`, `free`, `lsblk` & Inodes)

## Short Summary (TL;DR)
* **What it is:** Core Linux diagnostics for inspecting filesystem capacity, directory sizes, **inode exhaustion**, RAM usage, **page cache**, **swap**, and **OOM kills**.
* **How it works:** Use `df -h` (disk space), `df -i` (inodes), `du -sh *` / `ncdu` (folder sizes), `lsblk` (block devices), and `free -h` / `vmstat` (memory, buff/cache, available RAM).
* **Real-world production use:** Preventing disk-full DB crashes, tracking runaway container logs, distinguishing healthy Linux disk cache from true memory leaks, and diagnosing `OOMKilled` processes via `dmesg`.
* **Cost:** **`$0.00` (Free — built into Linux)**.

---

## 1. Why Disk & Memory Diagnostics Matter
"No space left on device" and OOM kills are two of the most common production outages—and both often have subtle causes (deleted-but-open files, inode exhaustion, or cache misreading).

---

## 2. How Does It Work?
1. **Disk Space & Inodes:** `df -h` shows GB used; `df -i` catches millions of tiny files exhausting inodes even when GB remain free. Use `du -xhd 1 /var | sort -h` to pinpoint large folders.
2. **Ghost Disk Usage:** If `df` shows 100% full but `du` shows free space, a deleted file is still held open by a process—find it with `lsof +L1` and restart/truncate.
3. **Memory Reality:** Look at the **`available`** column in `free -h` (not `free`), because Linux intentionally uses idle RAM for disk `buff/cache` and reclaims it immediately when apps need memory.
4. **OOM Checks:** `dmesg -T | grep -i "out of memory"` reveals which PID the OOM killer terminated.

---

## 3. How It Is Used in Real-World Production Apps
* **Alerts:** Page/alert at 80% disk usage, 85% inode usage, and sustained low `available` RAM or heavy swap thrashing (`vmstat 1`).

---

## 4. What Is the Cost?
* **`$0.00` (Free — built into Linux)**.
