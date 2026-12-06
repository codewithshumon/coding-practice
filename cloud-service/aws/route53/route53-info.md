# AWS Route 53 (DNS & Traffic Routing)

## Short Summary (TL;DR)
* **What it is:** AWS's highly available, globally distributed **DNS (Domain Name System)** web service (100% SLA) + domain registrar + health-checking/failover router.
* **How it works:** Hosts **Public Hosted Zones** (for internet domains like `api.example.com`) and **Private Hosted Zones** (for internal VPC DNS like `db.internal`), using **Alias records** to point root domains directly at CloudFront, ALB, or S3.
* **Real-world production use:** Routes user traffic to CloudFront/ALB, performs weighted Blue/Green or Canary DNS cutovers, and automatically fails over to a secondary AWS region if the primary region fails health checks.
* **Cost:** **`$0.50/month` per Hosted Zone** + **`$0.40` per million DNS queries** (Alias queries to AWS resources like CloudFront/ALB/S3 are **free**!).

---

## 1. What Is Route 53?
**Amazon Route 53** translates human-readable domain names (`api.example.com`) into IP addresses or AWS endpoints. It is named after TCP/UDP port `53` (the standard DNS port) and is one of the few AWS services backed by a **100% availability SLA**.

---

## 2. How Does It Work?
1. **Hosted Zones:**
   * **Public Hosted Zone:** Answers internet DNS queries for your domain (`example.com`).
   * **Private Hosted Zone:** Answers DNS queries *only* inside your linked VPCs (e.g., `redis.internal.corp`).
2. **Alias Records (AWS Superpower):** Standard DNS (`CNAME`) cannot be used on a root/apex domain (`example.com`). Route 53 **Alias** records let `example.com` point directly to an ALB, CloudFront distribution, or S3 bucket—and automatically track IP changes for free.
3. **Routing Policies:** Simple, Weighted (90%/10% canary), Latency-based (nearest region), Failover (Active-Passive DR), and Geolocation.
4. **ExternalDNS Integration:** In EKS, **ExternalDNS** watches `Ingress` resources and automatically creates/updates Route 53 DNS records for you.

---

## 3. How It Is Used in Real-World Production Apps
* **Zero-Touch Kubernetes DNS:** Deploy an `Ingress` with `host: api.example.com` $\rightarrow$ ExternalDNS creates the Route 53 `A (Alias)` record pointing to the ALB automatically.
* **Multi-Region Disaster Recovery:** Health checks monitor `us-east-1` ALB `/health`; if it fails, Route 53 shifts DNS to `eu-west-1` within ~60 seconds.
* **Domain Validation for ACM:** Route 53 automatically creates CNAME validation records so ACM issues/renews TLS certs with zero manual effort.

---

## 4. What Is the Cost?
* **Hosted Zone:** **`$0.50/month`** per zone (for the first 25 zones).
* **Standard DNS Queries:** **`$0.40` per 1 million queries** (first 1 billion queries/mo).
* **Alias Queries to AWS Resources (CloudFront, ALB, NLB, S3):** **`$0.00` (Free!)**.
* **Health Checks:** `$0.50/month` per AWS endpoint health check (`$0.75/month` for non-AWS endpoints).
* **Domain Registration:** Varies by TLD (e.g., `.com` is `~$14/year`).
