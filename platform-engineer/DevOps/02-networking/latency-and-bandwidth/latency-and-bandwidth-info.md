# Latency and Bandwidth (RTT, Throughput, Jitter & Bottlenecks)

## Short Summary (TL;DR)
* **What it is:** The two fundamental metrics of network performance—**latency** is *how fast a single packet arrives* (ms RTT), while **bandwidth/throughput** is *how much data fits per second* (Mbps/Gbps).
* **How it works:** Latency is limited by distance (speed of light), routing hops, handshakes (DNS/TCP/TLS), and queueing; bandwidth is limited by link capacity, packet loss, and **TCP window size** (Bandwidth-Delay Product).
* **Real-world production use:** Placing compute and databases in the **same region/AZ** for sub-millisecond latency, using CDNs & keep-alives to shrink RTT penalties, and choosing network-optimized instances for Kafka/backups.
* **Cost:** **Measurement tools (`ping`, `mtr`, `iperf3`) are `$0.00`**; cross-AZ/region traffic incurs cloud egress fees.

---

## 1. Latency vs Bandwidth
A truck full of hard drives has massive **bandwidth** (TB/hr) but awful **latency** (hours). Web APIs suffer far more from latency (chatty N+1 queries over 50ms RTT) than raw bandwidth.

---

## 2. How Does It Work?
1. **Tail Latency Matters:** Always track **`p95` and `p99`** latency alongside average (`p50`)—1% slow requests ruin user experience in fan-out microservices.
2. **Compound Handshakes:** Cold HTTPS connection = 1 RTT DNS + 1 RTT TCP + 1–2 RTT TLS + 1 RTT HTTP. Fix with **HTTP keep-alive, connection pools, HTTP/2–3, and TLS session resumption**.
3. **Measure Accurately:** `ping`/`mtr` (RTT & packet loss/jitter), `iperf3` (real TCP/UDP throughput between two hosts), `curl -w` (DNS/TCP/TLS/TTFB breakdown).

---

## 3. How It Is Used in Real-World Production Apps
* **Same-AZ Co-Location:** Keep app pods talking heavily to Redis/DBs inside the same region (and awareness-routed to local AZ when possible) to cut latency and cross-AZ egress bills.

---

## 4. What Is the Cost?
* **Tools (`iperf3`, `mtr`, `ping`):** **`$0.00` (Free)**.
