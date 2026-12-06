# Azure Front Door (Global CDN + WAF + Load Balancer)

## Short Summary (TL;DR)
* **What it is:** Azure's global **Layer-7 CDN, edge router, and Global WAF** (the Azure equivalent of **AWS CloudFront + WAF + Global Accelerator** combined).
* **How it works:** Anycast edge PoPs worldwide terminate HTTPS with **free auto-renewing managed TLS certs**, inspect requests with **Global WAF**, serve cached static files from **Blob Storage (via Private Link)**, and route dynamic API traffic over Microsoft's private WAN to AKS/App Gateway origins.
* **Real-world production use:** Global front door for multi-region SaaS apps (`us-east` + `eu-west` active-active failover), static React/Next.js hosting, and edge DDoS/WAF protection.
* **Cost:** **Standard tier starts at `~$35/month` base** + data transfer (`~$0.08/GB` US/EU); **Premium tier starts at `~$330/month` base** (adds **Private Link origins** + Managed WAF rules).

---

## 1. What Is Azure Front Door?
**Azure Front Door (AFD)** combines CDN caching, global multi-region HTTP load balancing, SSL offloading, and Web Application Firewall at Microsoft's global edge.

---

## 2. How Does It Work?
1. **Managed TLS:** Free auto-renewing SSL certificates for custom domains.
2. **Global Anycast Routing:** Users hit the nearest Microsoft Edge PoP; Front Door health-checks your origins (`eastus`, `westeurope`) and fails over in seconds if a region goes down.
3. **Private Link Origins (Premium):** Connects directly to internal-only AKS Load Balancers or private Blob Storage without exposing them to the public internet.

---

## 3. How It Is Used in Real-World Production Apps
* **Multi-Region HA + Global WAF:** One `https://api.company.com` endpoint routing to the closest healthy regional AKS cluster.
* **Static SPA Hosting:** Front Door + Private Blob Storage.

---

## 4. What Is the Cost?
* **Standard Tier:** **`~$35/month`** base + `~$0.081/GB` egress (US/EU) + `$0.005` per 10,000 requests.
* **Premium Tier (Private Link + Managed WAF):** **`~$330/month`** base + data transfer & requests.
