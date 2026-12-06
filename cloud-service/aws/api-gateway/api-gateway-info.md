# Amazon API Gateway (REST, HTTP & WebSocket APIs)

## Short Summary (TL;DR)
* **What it is:** AWS's fully managed, serverless **API front door** for publishing, securing, throttling, and monitoring **HTTP, REST, and WebSocket APIs** at massive scale.
* **How it works:** Accepts HTTPS requests at the edge, validates **JWT / Cognito / Lambda Authorizers**, enforces per-client **Rate Limiting & Usage Plans (API Keys)**, and proxies requests to **AWS Lambda**, **ECS/EKS private ALBs (via VPC Link)**, or **SQS/Step Functions**.
* **Real-world production use:** Serverless microservice gateways in front of Lambda, exposing **private internal ECS/EKS ALBs** safely without making the ALB public, and managed **WebSocket** APIs (`$connect`, `$disconnect`, `$default`) without running stateful servers.
* **Cost:** **Pay-per-million requests (`$0` idle cost!)** — **HTTP APIs cost `$1.00` per million requests** (first 1M/mo free for 12 months); **REST APIs cost `$3.50` per million**; **WebSocket APIs cost `$1.00` per million messages** + `$0.25` per million connection-minutes.

---

## 1. HTTP API vs. REST API vs. ALB
* **HTTP API (`$1.00/1M`):** Faster, 71% cheaper, native OIDC/JWT authorizers and VPC Link—use this by default for modern APIs!
* **REST API (`$3.50/1M`):** Adds API Keys/Usage Plans (for monetized partner APIs), request/response transformation templates, built-in caching, and direct AWS WAF attachment.
* **ALB vs. API Gateway:** At steady high throughput (e.g., 500M+ requests/month to EKS/ECS), **ALB (`~$16–$30/mo`)** is much cheaper than API Gateway (`$500/mo`); for spiky/serverless Lambda APIs or partner API Keys, **API Gateway** wins!

---

## 2. How It Is Used in Real-World Production Apps
* **Private VPC Link:** Keeps EKS/ECS ALBs completely `internal` while API Gateway handles JWT auth, rate throttling, and custom domain TLS (`api.example.com`) at the edge.

---

## 3. What Is the Cost?
* **HTTP API:** **`$1.00` per 1 million requests** (first 300M/mo).
* **REST API:** **`$3.50` per 1 million requests** (caching optional `$0.02/hr`+ depending on cache size).
* **WebSocket API:** **`$1.00` per 1 million messages** + `$0.25` per 1M connection-minutes.
