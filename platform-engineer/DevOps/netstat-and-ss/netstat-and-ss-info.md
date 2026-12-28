# `netstat` and `ss` (Socket, Port & Connection Inspection)

## Short Summary (TL;DR)
* **What it is:** Linux utilities that list active TCP/UDP sockets, listening ports, owning processes, connection states (`LISTEN`, `ESTABLISHED`, `TIME_WAIT`), and socket buffer queues.
* **How it works:** **`ss`** (modern `iproute2` tool) queries the kernel directly via Netlink—dramatically faster than legacy **`netstat`** (from `net-tools`) on servers with thousands of connections.
* **Real-world production use:** Confirming whether an app bound to `0.0.0.0` vs `127.0.0.1`, finding port conflicts, counting `TIME_WAIT`/`CLOSE_WAIT` leaks, and spotting full accept queues (`Recv-Q`/`Send-Q`).
* **Cost:** **`$0.00` (Free — built into Linux)**.

---

## 1. What Are `netstat` and `ss`?
When you see "Connection refused" or "Address already in use", `ss` immediately tells you what process is (or isn't) listening on that port and interface.

---

## 2. How Does It Work?
1. **Modern `ss` Cheat Sheet:**
   * `ss -tulnp` (listening TCP/UDP sockets, numeric ports, process/PID)
   * `ss -s` (summary counts of TCP states)
   * `ss -tan state close-wait` (find apps leaking unclosed sockets)
   * `ss -tpi` (internal TCP info like RTT/cwnd)
2. **Legacy `netstat` Equivalent:** `netstat -tulnp` (still seen on older systems/runbooks).
3. **Key Diagnostic Clue:** High `CLOSE_WAIT` = *your app* forgot to close sockets; high `Recv-Q` on `LISTEN` = app can't `accept()` fast enough (`somaxconn` bottleneck).

---

## 3. How It Is Used in Real-World Production Apps
* **Fast Connectivity Split:** If `ss -tulnp` shows the service listening on `127.0.0.1:8080`, external hosts/LBs will always get Connection Refused until bound to `0.0.0.0:8080`.

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
