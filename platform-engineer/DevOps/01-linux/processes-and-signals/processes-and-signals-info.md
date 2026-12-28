# Linux Processes & Signals (`ps`, `top`, `kill` & `SIGTERM`)

## Short Summary (TL;DR)
* **What it is:** How the Linux kernel tracks running programs (**PIDs**, parent/child trees, states) and communicates lifecycle events using **POSIX signals**.
* **How it works:** Inspect processes with `ps aux`, `pgrep`, `top`/`htop`, and `/proc/<pid>`; control them with `kill -SIGTERM` (graceful shutdown), `SIGHUP` (reload config), `SIGKILL` (forced kill), and `SIGSTOP`/`SIGCONT`.
* **Real-world production use:** Ensuring apps trap `SIGTERM` (especially as `PID 1` in Docker/Kubernetes) so in-flight HTTP requests finish cleanly during rolling deployments instead of dropping connections.
* **Cost:** **`$0.00` (Free — built into Linux)**.

---

## 1. What Are Processes & Signals?
A process is an executing instance of a program with isolated virtual memory, open file descriptors, and a numeric PID. Signals are asynchronous notifications sent to a process.

---

## 2. How Does It Work?
1. **Key Signals:** `SIGTERM (15)` asks the app to shut down gracefully; `SIGINT (2)` is Ctrl+C; `SIGHUP (1)` commonly reloads config (e.g., NGINX); `SIGKILL (9)` terminates immediately and cannot be caught.
2. **Process States:** Running (`R`), Sleeping (`S`), Uninterruptible I/O wait (`D`), Stopped (`T`), and **Zombie (`Z`)** (finished child waiting for parent to reap exit status).
3. **Foreground/Background:** `&`, `jobs`, `fg`, `bg`, `nohup`, `nice`/`renice` (CPU priority).

---

## 3. How It Is Used in Real-World Production Apps
* **Graceful Shutdown in K8s:** Kubernetes sends `SIGTERM`, waits `terminationGracePeriodSeconds` (default 30s), then sends `SIGKILL`. Apps in Docker must use exec-form `CMD` (or `tini`) so they receive `SIGTERM`.

---

## 4. What Is the Cost?
* **`$0.00` (Free — built into Linux)**.
