# Docker Resource Limits (CPU, Memory, OOM & PIDs via cgroups)

## Short Summary (TL;DR)
* **What it is:** Capping how much **CPU, RAM, swap, disk I/O, and process count (PIDs)** a single container can consume so one runaway app cannot starve the entire host.
* **How it works:** Docker configures Linux **cgroups v2** flags (`--memory`, `--cpus`, `--pids-limit`) enforced directly by the kernel. Exceeding `--memory` triggers the **OOM Killer (`Exit 137`)**; exceeding `--cpus` smoothly throttles CPU time.
* **Real-world production use:** Preventing "noisy neighbor" crashes on shared hosts/Compose stacks and tuning JVM/Node heap sizes below container memory limits.
* **Cost:** **`$0.00` (Free — Linux kernel cgroups)**.

---

## 1. Why Set Resource Limits?
By default, a Docker container has **zero limits**—a single memory leak or fork bomb can freeze SSH and take down every other container on the server.

---

## 2. How Does It Work?
1. **CLI Flags:** `docker run --cpus="1.5" --memory="512m" --memory-swap="512m" --pids-limit=200 myapp` (setting `memory-swap` equal to `memory` disables swap thrashing).
2. **Compose Syntax:**
   ```yaml
   deploy:
     resources:
       limits: { cpus: "1.0", memory: 512M }
       reservations: { cpus: "0.25", memory: 128M }
   ```
3. **Runtime Awareness:** Set `NODE_OPTIONS=--max-old-space-size=384` (or Java `-XX:MaxRAMPercentage=75.0`) so GC runs before hitting the hard cgroup limit.

---

## 3. How It Is Used in Real-World Production Apps
* **Inspect Live Usage:** `docker stats` displays live CPU%, Mem/Limit, Net I/O, Block I/O, and PIDs across all running containers.

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
