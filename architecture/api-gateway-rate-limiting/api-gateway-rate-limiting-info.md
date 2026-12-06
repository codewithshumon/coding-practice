# API Gateway & Rate Limiting

## Short Summary (TL;DR)
* **What it is:** A centralized **single entry point** (NGINX Ingress, Kong, Envoy Gateway, AWS API Gateway, or ALB + WAF) sitting in front of all microservices to handle **routing, TLS, authentication, CORS, and rate limiting**.
* **How it works:** Terminates HTTPS, validates JWTs or forwards to auth, routes `/node`, `/python`, `/go` to internal Services, and enforces **Token Bucket / Sliding Window** rate limits (using NGINX `limit-rps` or distributed **Redis** counters), returning `429 Too Many Requests` + `Retry-After` headers when exceeded.
* **Real-world production use:** Protects backend APIs from brute-force logins, noisy/buggy client retry storms, and DDoS spikes while hiding internal microservice topology from the browser.
* **Cost:** **NGINX Ingress / Envoy Gateway / Kong OSS are `$0` (Open Source)**; **AWS API Gateway** costs `$1.00–$3.50` per million requests.

---

## 1. Key Responsibilities of an API Gateway
1. **Routing & Path Rewriting:** Maps `https://api.example.com/node/health` $\rightarrow$ `node-api:3000/health`.
2. **Rate Limiting Algorithms:**
   * **Token Bucket (NGINX / Redis):** Allows short bursts up to bucket size while enforcing steady average RPS.
   * **Sliding Window Log/Counter (Redis):** Prevents boundary spikes (e.g., 100 reqs at `:59s` + 100 reqs at `:01s`).
3. **BFF (Backend-for-Frontend) & Versioning:** `/v1/...` vs `/v2/...` and strict `CORS` allowlists.

---

## 2. How It Is Used in Real-World Production Apps
* **2-Tier Protection:** **Edge Rate Limiting** (Cloudflare / AWS WAF: block 10,000+ req/min DDoS) + **Per-User/Tenant Rate Limiting** (Redis sliding window in NestJS/Go: e.g., 60 req/min per API key).

---

## 3. What Is the Cost?
* **NGINX / Envoy / Kong OSS:** **`$0.00` (Free)**.
* **AWS API Gateway (HTTP API):** `$1.00` per 1 million requests.
