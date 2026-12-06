# Google Cloud DNS

## Short Summary (TL;DR)
* **What it is:** GCP's high-volume, **100%-SLA Anycast DNS service** (the GCP equivalent of **AWS Route 53** / **Azure DNS**), supporting **Public Zones**, **Private Zones**, **DNSSEC**, and **Response Policies**.
* **How it works:** Public Zones serve internet DNS (`api.example.com`); Private Zones resolve internal VPC names (`db.internal`) and Private Service Connect endpoints; **ExternalDNS** in GKE updates records automatically.
* **Real-world production use:** Manages production domains, automatic ACM/Certificate Manager DNS validation, split-horizon DNS (public vs. private IPs for the same domain), and multi-region health-checked routing.
* **Cost:** **`$0.20/month` per Managed Zone** (cheaper than AWS/Azure's `$0.50/mo`!) + **`$0.40` per million DNS queries**.

---

## 1. What Is Cloud DNS?
**Google Cloud DNS** provides programmable, low-latency authoritative DNS backed by Google's global Anycast network and a 100% availability SLA.

---

## 2. How Does It Work?
1. **Managed Zones:** Public, Private (bound to specific VPCs), Peering, or Forwarding (for hybrid on-prem DNS).
2. **Routing Policies:** Weighted Round Robin (Canary), Geolocation, and Health-checked Failover.

---

## 3. How It Is Used in Real-World Production Apps
* **GKE + ExternalDNS:** Automatically creates/deletes `A` and `TXT` records when `Ingress`/`HTTPRoute` objects change.

---

## 4. What Is the Cost?
* **Managed Zone:** **`$0.20/month`** per zone (for the first 25 zones).
* **Queries:** **`$0.40` per 1 million queries** (first 1B/mo; Private DNS queries are free!).
