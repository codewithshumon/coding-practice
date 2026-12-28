# DNS (Domain Name System, Records & Resolution)

## Short Summary (TL;DR)
* **What it is:** The internet's distributed phonebook translating human-readable domain names (`api.example.com`) into IP addresses and service metadata.
* **How it works:** A client queries a **recursive resolver** (`8.8.8.8`/VPC DNS), which walks **Root → TLD (`.com`) → Authoritative nameserver**, caching answers according to each record's **TTL**.
* **Real-world production use:** Routing domains to ALBs/CloudFront (`ALIAS`/`CNAME`/`A`), verifying domain ownership & email auth (`TXT`, `MX`, `SPF`, `DKIM`), internal Kubernetes service discovery (`svc.cluster.local`), and low-TTL blue/green DNS cutovers.
* **Cost:** **Protocol is `$0.00`**; Route 53 hosted zones cost **$0.50/zone/month** + queries; Cloudflare DNS is **free**.

---

## 1. What Is DNS?
DNS decouples stable domain names from ephemeral server IPs so you can replace backends, fail over regions, and run multi-tenant routing transparently.

---

## 2. How Does It Work?
1. **Key Record Types:** `A` (IPv4), `AAAA` (IPv6), `CNAME` (alias to another hostname; not allowed at zone apex), `ALIAS` (provider apex alias), `MX` (mail), `TXT` (verification/SPF), `NS` (nameservers), `PTR` (reverse DNS), `SRV` (service+port).
2. **TTL (Time to Live):** Controls cache duration in seconds. Lower TTL to `60s` *before* migrations for fast cutover/rollback, then raise to `300–3600s` for performance.
3. **Tools:** `dig +trace example.com`, `dig @1.1.1.1 api.example.com`, `nslookup`.

---

## 3. How It Is Used in Real-World Production Apps
* **Split-Horizon & K8s DNS:** Internal private hosted zones resolve DBs to private IPs inside VPCs; **CoreDNS** resolves internal K8s services.

---

## 4. What Is the Cost?
* **Cloudflare Free DNS:** **`$0.00`**.
* **AWS Route 53:** `$0.50/hosted zone/month` + `$0.40/million queries`.
