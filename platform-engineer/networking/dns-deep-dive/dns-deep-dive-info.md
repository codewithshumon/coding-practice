# DNS Deep Dive (Public, Private, CoreDNS & TTL)

## Short Summary (TL;DR)
* **What it is:** The internet's and Kubernetes' distributed phonebook (**Domain Name System**)—translating human names (`api.example.com`, `node-api.prod.svc.cluster.local`) into IP addresses via UDP/TCP port `53`.
* **How it works:** Clients query a **Recursive Resolver** (`1.1.1.1`, `8.8.8.8`, VPC `.2` resolver, or Kubernetes **CoreDNS**), which walks Root $\rightarrow$ TLD (`.com`) $\rightarrow$ **Authoritative Name Server** (Route 53 / Cloudflare) and caches results for **TTL** seconds.
* **Real-world production use:** Zero-downtime cutovers (lowering TTL to `60s` 24 hours before migrating Load Balancers!), **Split-Horizon DNS** (private IPs inside VPC, public IPs outside), **CoreDNS `ndots:5`** tuning in Kubernetes, and SPF/DKIM/DMARC email records.
* **Cost:** **DNS Protocol / CoreDNS are `$0.00`**; Cloudflare DNS is `$0` free; Route 53 / Azure DNS is `$0.50/zone/mo` (`$0.20` on GCP).

---

## 1. Essential DNS Record Types
* **`A` / `AAAA`:** Maps domain $\rightarrow$ IPv4 / IPv6 address.
* **`CNAME`:** Maps domain $\rightarrow$ another domain *(NOT allowed at root apex `example.com`!)*.
* **`ALIAS` / CNAME Flattening (Route 53 / Cloudflare):** Allows root domain `example.com` to point to an ALB/CloudFront DNS name.
* **`TXT`:** Domain verification (ACM, Google), SPF/DKIM/DMARC.
* **`NS` & `SOA`:** Authoritative nameservers and zone metadata.

---

## 2. Kubernetes DNS Gotcha (`ndots:5`)
In Kubernetes (`/etc/resolv.conf` inside Pods), `ndots:5` causes a Pod calling `api.stripe.com` (only 2 dots!) to try **4 internal CoreDNS lookups first** (`api.stripe.com.prod.svc.cluster.local`, `.svc.cluster.local`, `.cluster.local`...) before querying external DNS! High-traffic Pods can overload CoreDNS unless using `NodeLocal DNSCache` or trailing dots / tuned `dnsConfig`.

---

## 3. What Is the Cost?
* **CoreDNS / Cloudflare DNS:** **`$0.00` (Free)**.
* **Route 53 / Cloud DNS / Azure DNS:** `$0.20–$0.50/zone/month`.
