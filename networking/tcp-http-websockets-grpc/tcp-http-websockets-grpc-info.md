# TCP, HTTP/2/3, WebSockets & gRPC (Production Transport Protocols)

## Short Summary (TL;DR)
* **What they are:** The core network transport & application protocols powering microservices, load balancers, and real-time APIs (`TCP` 3-way handshake, `HTTP/1.1` vs `HTTP/2` vs `HTTP/3`, `WebSockets`, and `gRPC`).
* **How they work:** **TCP** establishes reliable byte streams (`SYN` $\rightarrow$ `SYN-ACK` $\rightarrow$ `ACK`) and tears down via `TIME_WAIT`; **HTTP/2** multiplexes streams over 1 TLS connection; **WebSockets** upgrade HTTP (`101 Switching Protocols`) to full-duplex persistent sockets; **gRPC** runs binary **Protobuf** over HTTP/2.
* **Real-world production use:** Tuning ALB/NGINX **idle timeouts** (`> keepAliveTimeout` in Node.js to avoid random `502 Bad Gateway` errors!), configuring WebSocket sticky/timeout rules for Go/Socket.IO (`VoiceSeek`, `Smart Academy`), and preventing `TIME_WAIT` / `conntrack` port exhaustion under high RPS.
* **Cost:** **`$0.00` (Open Internet Standards)**; tuning keepalives & HTTP/2 reduces Load Balancer LCU costs and latency significantly.

---

## 1. Classic Production Pitfalls Every Senior DevOps Solves
1. **Random `502 Bad Gateway` on ALB + Node.js (`Express` / `NestJS`):** Node's default `keepAliveTimeout` is `5s`, while AWS ALB's idle timeout is `60s`. If Node closes a pooled connection at the exact millisecond ALB sends a request $\rightarrow$ **`502`**! **Fix:** Set Node `server.keepAliveTimeout = 65000` (`> 60s`).
2. **WebSockets & ALB/NGINX:** Long-lived `ws://` / `wss://` connections drop at 60s if `proxy-read-timeout` / ALB idle timeout is too low—tune idle timeout (e.g., `300s`–`3600s`) and send heartbeat `ping`/`pong` frames every `25s`.
3. **gRPC Load Balancing in K8s:** Because HTTP/2 keeps 1 persistent TCP connection, standard K8s L4 `ClusterIP` Services send **all** gRPC traffic to **1 Pod** unless you use headless Services (`clusterIP: None`) + client-side LB or an L7 proxy (Envoy/NGINX/Istio)!

---

## 2. What Is the Cost?
* **Protocols & Kernel Tuning:** **`$0.00` (Free)**.
