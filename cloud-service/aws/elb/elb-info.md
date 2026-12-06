# AWS ELB (ALB & NLB — Elastic Load Balancing)

## Short Summary (TL;DR)
* **What it is:** AWS's managed Layer-7 (**Application Load Balancer / ALB**) and Layer-4 (**Network Load Balancer / NLB**) traffic distribution services across multiple Availability Zones.
* **How it works:** Sits in public (or internal) subnets, accepts incoming client connections, performs health checks against target EC2 instances or EKS Pod IPs (`target-type: ip`), and routes healthy traffic with automatic scaling.
* **Real-world production use:** **ALB** handles HTTPS termination (ACM), path/host routing (`/node`, `/python`, `/go`), and AWS WAF integration for EKS `Ingress`; **NLB** handles ultra-low-latency TCP/UDP, static IPs, or `ingress-nginx` passthrough.
* **Cost:** **`~$16–$22/month` base** (`~$0.0225/hour`) per ALB/NLB **plus LCU/NLCU usage** (`$0.008/LCU-hour` for ALB, `$0.006/NLCU-hour` for NLB).

---

## 1. What Is ELB (ALB vs. NLB)?
* **ALB (Application Load Balancer — Layer 7 HTTP/HTTPS):** Understands URLs, HTTP headers, hostnames, WebSockets, and gRPC. Terminates TLS using ACM certs and integrates with **AWS WAF** and **Cognito**.
* **NLB (Network Load Balancer — Layer 4 TCP/UDP/TLS):** Ultra-fast (millions of req/sec, microsecond latency), provides **static Elastic IPs** per AZ, and preserves client source IPs—commonly used in front of `ingress-nginx` in EKS.

---

## 2. How Does It Work?
1. **Listeners:** Listen on port `443` (HTTPS) or `80` (HTTP $\rightarrow$ redirect `301` to `443`).
2. **Rules (ALB):** Inspect `Host` (`api.example.com`) and `Path` (`/node/*`) to forward to the matching **Target Group**.
3. **Target Groups & Health Checks:** Periodically hit `/health` on every backend EC2 instance or EKS Pod IP; unhealthy targets are drained and skipped automatically.
4. **EKS AWS Load Balancer Controller:** Watches Kubernetes `Ingress` and `Service (type: LoadBalancer)` objects and automatically provisions/updates ALBs and NLBs.

---

## 3. How It Is Used in Real-World Production Apps
* **Option A (ALB directly as Ingress):** One shared ALB (`alb.ingress.kubernetes.io/group.name`) routes `/node`, `/python`, and `/go` directly to EKS Pod IPs (`target-type: ip`) with ACM TLS + AWS WAF.
* **Option B (NLB $\rightarrow$ NGINX Ingress):** An NLB passes TCP `80`/`443` straight to `ingress-nginx` inside EKS (great if you want full NGINX annotations like `limit-rps` or custom Lua/snippets).
* **Production Best Practices:**
  * Share **1 ALB** across multiple `Ingress` rules (via `group.name`) instead of creating 10 ALBs (`10 × $20 = $200/mo` wasted).
  * Always enable **Deletion Protection** and **Access Logs** (to S3) on production ALBs.

---

## 4. What Is the Cost?
* **ALB:** `$0.0225/hour` (**`~$16.20/month`**) + `$0.008` per LCU-hour (based on new connections, active connections, bandwidth, and rule evaluations).
* **NLB:** `$0.0225/hour` (**`~$16.20/month`**) + `$0.006` per NLCU-hour.
* **Cross-Zone Load Balancing:** Free on ALB; `$0.01/GB` if enabled on NLB across AZs.

**Free Tier:** 750 hours/month + 15 LCUs/NLCUs for the first 12 months of a new AWS account.
