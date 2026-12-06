# NGINX (Reverse Proxy, Load Balancer & Kubernetes Ingress)

## Short Summary (TL;DR)
* **What it is:** A high-performance, event-driven **web server, reverse proxy, Layer-7 load balancer, and API gateway**—also powering **NGINX Ingress Controller** inside Kubernetes.
* **How it works:** Uses an asynchronous, non-blocking event loop (handling tens of thousands of concurrent connections with minimal RAM) to terminate TLS, enforce rate limits (`limit_req`), rewrite URLs, serve static assets, and proxy traffic to backend upstreams (`node-api`, `python-api`, `go-api`).
* **Real-world production use:** Runs inside Kubernetes as **`ingress-nginx`** (`Ingress` routing `/node`, `/python`, `/go` with TLS + `ssl-redirect` + `limit-rps`), or as a hardened edge reverse proxy in front of internal services.
* **Cost:** **NGINX OSS & `ingress-nginx` are `$0.00` (100% Free & Open Source)**; NGINX Plus (commercial enterprise support/WAF) is paid per instance.

---

## 1. What Is NGINX?
**NGINX** is the most widely used reverse proxy and Kubernetes Ingress Controller in the world, prized for tiny memory usage, rock-solid stability, and rich traffic-control features.

---

## 2. How Does It Work?
1. **Reverse Proxy & Path Routing:** Receives external HTTPS (`:443`), strips TLS, rewrites paths (`/node/health` $\rightarrow$ `/health`), and forwards HTTP to backend Services.
2. **Security & Rate Limiting:** Enforces `ssl-redirect`, security headers (`HSTS`, `X-Frame-Options`), and `limit-rps` per client IP.
3. **WebSockets & gRPC:** Supports `Upgrade` headers natively for Socket.IO / Go WebSocket services.

---

## 3. How It Is Used in Real-World Production Apps
* **Kubernetes Edge (`ingress-nginx`):** One `ingress-nginx` Deployment routes all microservices under a single Load Balancer with Let's Encrypt TLS (`cert-manager`) and Prometheus `/metrics` scraping.

---

## 4. What Is the Cost?
* **NGINX OSS / `ingress-nginx`:** **`$0.00` (Free)**.
* **NGINX Plus:** Commercial license (`~$2,500+/instance/year`—most K8s teams use OSS `ingress-nginx` or Envoy Gateway).
