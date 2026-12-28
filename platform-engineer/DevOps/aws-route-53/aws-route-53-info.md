# AWS Route 53 (Managed DNS, Routing Policies & Health Checks)

## Short Summary (TL;DR)
* **What it is:** AWS's highly available, globally anycast **authoritative DNS service** (100% SLA) offering domain registration, public/private hosted zones, routing policies, and health checks.
* **How it works:** Resolves domains natively to AWS targets via free **`ALIAS` records** (even at zone apex `example.com` → ALB/CloudFront/S3) and manages internal VPC DNS via **Private Hosted Zones**.
* **Real-world production use:** Automated Kubernetes DNS via **ExternalDNS**, **weighted** blue/green/canary DNS cutovers, **failover** routing, latency-based multi-region traffic, and **ACM DNS-01** validation.
* **Cost:** **`$0.50/hosted zone/month`** (first 25 zones) + `$0.40/million` standard queries (**Alias queries to AWS targets are `$0.00`!**).

---

## 1. What Makes Route 53 Special on AWS?
Standard DNS forbids `CNAME` records at the root domain (`example.com`). Route 53 **`ALIAS`** records solve this seamlessly with zero extra query charges and auto-track changing ALB/CloudFront IPs!

---

## 2. How Does It Work?
1. **Routing Policies:**
   * **Simple:** Single IP/target.
   * **Weighted:** Split % traffic (e.g., 90% v1 / 10% v2 migrations).
   * **Latency / Geolocation:** Route users to nearest AWS region.
   * **Failover:** Automatic primary → DR cutover tied to **Health Checks**.
2. **Private Hosted Zones:** Resolve `db.internal.company` inside VPCs only—invisible to the public internet.
3. **Zero-Downtime Migrations:** Drop TTL to `60s` 24 hours before switching records so clients converge fast.

---

## 3. How It Is Used in Real-World Production Apps
* **ACM + ExternalDNS:** Route 53 auto-validates free TLS certificates and keeps Ingress DNS records synced declaratively from Kubernetes.

---

## 4. What Is the Cost?
* **Hosted Zone:** `$0.50/month` + queries (Alias to ALB/CloudFront/S3 = free!).
