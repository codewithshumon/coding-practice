# AWS Load Balancers (ALB, NLB & Target Groups)

## Short Summary (TL;DR)
* **What it is:** AWS's managed **Elastic Load Balancing (ELB)** service distributing incoming traffic across healthy EC2s, ECS tasks, EKS Pods, or Lambdas across multiple Availability Zones.
* **How it works:** Listeners accept traffic on ports/protocols, evaluate routing rules, and forward to **Target Groups** continuously monitored by health checks—**ALB (L7 HTTP/HTTPS)** vs **NLB (L4 TCP/UDP)**.
* **Real-world production use:** Terminating free **ACM TLS** certs on ALB, routing multiple domains/paths to microservices, attaching **AWS WAF**, and using NLB for static IPs / raw TCP / gRPC / Ingress.
* **Cost:** **Base ~$16–$22/month** (`$0.0225/hr` ALB/NLB) + LCU/NLCU traffic units (1st ALB free tier 750 hrs/mo for 12 mo).

---

## 1. ALB vs NLB
* **ALB (Application LB — L7):** Host/path/header routing, ACM TLS termination, WAF, Lambda targets, OIDC auth, WebSockets, gRPC. **Default for web/APIs!**
* **NLB (Network LB — L4):** Ultra-low latency, millions of RPS, **static Elastic IPs**, preserves source client IP, TCP/UDP/TLS passthrough.

---

## 2. How Does It Work?
1. **Target Group Types:** `instance` (EC2), `ip` (ECS Fargate / EKS VPC CNI Pod IPs — zero extra hop!), `lambda`.
2. **Deregistration Delay:** Tune draining timeout (`30s` instead of default `300s`) for fast rolling deploys while still finishing in-flight requests.
3. **Consolidation Saves Money:** Share **one ALB** across 10+ microservices via host/path rules or Kubernetes Ingress groups instead of paying `$16–$25/mo` per service!

---

## 3. How It Is Used in Real-World Production Apps
* **Production Edge:** Route 53 → (optional CloudFront + WAF) → Multi-AZ ALB (public subnets) → Private EKS/ECS/EC2 targets.

---

## 4. What Is the Cost?
* **ALB:** `~$0.0225/hr` (~$16.20/mo) + LCU (~$0.008/LCU-hr).
