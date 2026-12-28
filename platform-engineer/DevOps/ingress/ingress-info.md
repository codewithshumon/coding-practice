# Kubernetes Ingress & Gateway API (HTTP/TLS Routing)

## Short Summary (TL;DR)
* **What it is:** Kubernetes' **Layer 7 HTTP/HTTPS entry layer** routing external domain names and URL paths to internal `ClusterIP` Services—with TLS termination, redirects, and WAF support.
* **How it works:** An **Ingress Controller** (AWS Load Balancer Controller, NGINX, Traefik, Envoy Gateway) watches `Ingress` / `HTTPRoute` manifests and configures the underlying proxy or cloud ALB.
* **Real-world production use:** Hosting 20+ microservices behind **one shared Load Balancer** (`api.example.com`, `app.example.com/v2`), paired with **`cert-manager`** and **`ExternalDNS`**.
* **Cost:** **Ingress controllers are `$0.00` (Free)**; typically shares 1 cloud ALB (~$16–$25/mo) across all hosts.

---

## 1. What Is Ingress (and Gateway API)?
Without Ingress, every HTTP service needs its own expensive cloud Load Balancer. Ingress routes by `Host:` and `Path:` through one consolidated edge. *(**Gateway API** is the modern, role-oriented successor to Ingress.)*

---

## 2. How Does It Work?
1. **Routing Rules:** Map `api.example.com/` → `api-svc:80`, `app.example.com/` → `web-svc:80` with `tls:` referencing a K8s TLS Secret.
2. **Controller Matters:** Annotations vary by controller (`nginx.ingress.kubernetes.io/...` vs `alb.ingress.kubernetes.io/...`); Gateway API standardizes traffic splitting, header matching, and canary weights cleanly.
3. **Automation Pair:** Combine with `cert-manager` (auto TLS) + `ExternalDNS` (auto Route 53/Cloudflare records).

---

## 3. How It Is Used in Real-World Production Apps
* **Production Choice:** On AWS EKS, use **AWS Load Balancer Controller** (ALB group sharing) or **Envoy Gateway / Cilium Gateway** behind NLB.

---

## 4. What Is the Cost?
* **OSS Controllers:** **`$0.00`** + 1 shared ALB/NLB.
