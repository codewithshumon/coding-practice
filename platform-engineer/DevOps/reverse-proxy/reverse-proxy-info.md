# Reverse Proxy (Edge Routing, TLS Termination & Caching)

## Short Summary (TL;DR)
* **What it is:** A server placed in front of backend applications that accepts client requests, forwards them internally, and returns responses—hiding internal topology and IPs.
* **How it works:** Unlike a **forward proxy** (which sits in front of *clients*), a **reverse proxy** sits in front of *servers* to handle TLS termination, URL routing, compression, caching, headers, rate limiting, and buffering.
* **Real-world production use:** **NGINX**, **Caddy**, **Traefik**, and **Envoy** fronting Node/Python/Go apps on VMs, Docker Compose stacks, and Kubernetes Ingress gateways.
* **Cost:** **`$0.00` (Free & Open Source — NGINX/Caddy/Traefik/Envoy)**.

---

## 1. What Is a Reverse Proxy?
App runtimes (Gunicorn, Node, Go) excel at business logic; a reverse proxy shields them from slow clients, handles TLS/HTTP2, serves static assets, and routes multiple apps over port `443`.

---

## 2. How Does It Work?
1. **Routing:** Forward `api.example.com/*` → `localhost:3000`, `app.example.com/*` → `localhost:8000` from one public IP.
2. **Forwarded Headers:** Pass `Host`, `X-Real-IP`, `X-Forwarded-For`, and `X-Forwarded-Proto` so backend apps know the real client IP and original HTTPS scheme.
3. **Protection & Performance:** Rate limiting, request size limits (`client_max_body_size`), gzip/brotli compression, upstream keep-alive pooling, and slowloris buffering.

---

## 3. How It Is Used in Real-World Production Apps
* **Security Boundary:** Run backend apps bound strictly to `127.0.0.1` or private networks so all external traffic must pass through the hardened reverse proxy first.

---

## 4. What Is the Cost?
* **`$0.00` (Free & Open Source)**.
