# Azure DNS (Public & Private DNS Zones)

## Short Summary (TL;DR)
* **What it is:** Azure's globally distributed, 100%-SLA **DNS hosting service** (the Azure equivalent of **AWS Route 53**), supporting **Public DNS Zones** and **Private DNS Zones** for VNet/Private Endpoints.
* **How it works:** Public Zones resolve internet domains (`api.example.com`) using **Alias records** pointing to Front Door/Public IPs; **Private DNS Zones** (e.g., `privatelink.postgres.database.azure.com`) auto-resolve Private Endpoint IPs inside linked VNets.
* **Real-world production use:** ExternalDNS in AKS auto-updates Public DNS records, while Private DNS Zones are mandatory for Private Endpoints (Key Vault, Blob, ACR, Postgres).
* **Cost:** **`$0.50/month` per Hosted Zone** + **`$0.40` per million DNS queries** (first 1 billion queries/mo).

---

## 1. What Is Azure DNS?
**Azure DNS** manages both public internet DNS records and private internal VNet DNS resolution using Microsoft's global Anycast name servers.

---

## 2. How Does It Work?
1. **Public DNS Zones:** Host your domain (`example.com`) with `A`, `AAAA`, `CNAME`, `TXT`, and **Alias** records.
2. **Private DNS Zones:** Linked to Hub & Spoke VNets so `mydb.postgres.database.azure.com` resolves to `10.10.5.4` (Private Endpoint IP) inside the VNet instead of a public IP.
3. **Azure Traffic Manager (optional add-on):** Provides DNS-level multi-region failover and weighted routing.

---

## 3. How It Is Used in Real-World Production Apps
* **AKS + ExternalDNS:** Automatically creates `A` / `TXT` records when you deploy a Kubernetes `Ingress`.
* **Private Link Resolution:** Central `Hub VNet` hosts all `privatelink.*` Private DNS Zones for enterprise-wide private PaaS access.

---

## 4. What Is the Cost?
* **DNS Zone (Public or Private):** **`$0.50/month`** per zone (first 25 zones).
* **Queries:** **`$0.40` per 1 million queries** (first 1B/mo; Private DNS queries are free up to 1B/mo or `$0.40/M` depending on zone).
