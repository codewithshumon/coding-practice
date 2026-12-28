# TCP vs UDP (Transport Layer Protocols)

## Short Summary (TL;DR)
* **What it is:** The two core **Layer 4** transport protocols carrying data between host ports—**TCP** prioritizes reliability and order, while **UDP** prioritizes minimal latency and low overhead.
* **How it works:** **TCP** performs a **3-way handshake** (`SYN` → `SYN-ACK` → `ACK`), tracks sequence numbers, retransmits lost packets, and applies congestion control. **UDP** sends independent datagrams with no handshake or guaranteed delivery.
* **Real-world production use:** TCP powers **HTTP/1.1–2, SSH, TLS, PostgreSQL, Redis, Kafka**; UDP powers **DNS lookups, NTP, QUIC/HTTP3, VoIP, gaming, and WireGuard VPN**.
* **Cost:** **`$0.00` (Free — core internet protocols)**.

---

## 1. What Is the Difference Between TCP and UDP?
TCP is like certified mail with delivery receipts; UDP is like tossing postcards as fast as possible without waiting for confirmations.

---

## 2. How Does It Work?
1. **TCP Guarantees:** Connection-oriented, ordered byte stream, checksums, retransmission, flow/congestion control, graceful teardown (`FIN`/`ACK`). Higher latency on packet loss.
2. **UDP Simplicity:** 8-byte header, connectionless, supports broadcast/multicast, zero head-of-line blocking (which is why **HTTP/3 uses QUIC over UDP** with app-level reliability).
3. **Firewall Rules:** Both require matching protocol rules (e.g., DNS needs UDP 53 *and* TCP 53 for large responses).

---

## 3. How It Is Used in Real-World Production Apps
* **Health Checks & Timeouts:** Recognize TCP `TIME_WAIT` exhaustion on high-RPS proxies and keep-alive connection pooling to avoid repeated 3-way handshakes.

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
