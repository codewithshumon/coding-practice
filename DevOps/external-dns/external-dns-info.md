# ExternalDNS (Automated Kubernetes DNS Management)

## Short Summary (TL;DR)
* **What it is:** A Kubernetes SIG-Network controller that **automatically creates, updates, and deletes DNS records** in **AWS Route 53, Cloudflare, Azure DNS, or Google Cloud DNS** directly from Kubernetes `Ingress`, `Gateway/HTTPRoute`, and `Service` objects.
* **How it works:** Runs as a Deployment in Kubernetes using **IRSA / Workload Identity** (or a scoped Cloudflare API token); whenever you deploy an `Ingress` with `host: api.example.com`, ExternalDNS calls the DNS provider API to point `api.example.com` at your Load Balancer/Ingress IP and writes a `TXT` ownership record so it never touches unrelated DNS records.
* **Real-world production use:** Enables 100% self-service GitOps domains—merging a Helm/Argo CD `Ingress` PR automatically provisions DNS + `cert-manager` TLS with zero manual DNS clicks!
* **Cost:** **`$0.00` (100% Free & Open Source, Apache-2.0)**; pay only your standard Route 53 / Cloud DNS zone & query fees.

---

## 1. How ExternalDNS Works Safely in Production
1. **TXT Registry Ownership (`--txt-owner-id`):** ExternalDNS creates a companion `TXT` record for every `A`/`CNAME` it manages—guaranteeing two clusters never overwrite each other's DNS records or delete manual company MX/SPF records!
2. **Sync Policies:**
   * `upsert-only`: Creates & updates DNS records, never deletes (safest during migrations).
   * `sync`: Creates, updates, **and deletes** DNS records when an `Ingress` is removed.
3. **Domain Filters (`--domain-filter=example.com`):** Restricts ExternalDNS to only approved domains, paired with least-privilege IAM permissions.

---

## 2. How It Is Used in Real-World Production Apps
* **Ingress + ExternalDNS + cert-manager:** Deploy 1 `Ingress` YAML $\rightarrow$ ALB/NGINX gets an IP $\rightarrow$ **ExternalDNS** points `api.example.com` to that IP $\rightarrow$ **cert-manager** issues a Let's Encrypt TLS certificate automatically!

---

## 3. What Is the Cost?
* **ExternalDNS:** **`$0.00` (Free & Open Source)**.
