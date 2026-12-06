# Cloudflare (DNS, Global CDN, WAF, DDoS & Zero-Trust Tunnels)

## Short Summary (TL;DR)
* **What it is:** The world's most popular **edge network & cloud security provider**—sitting in front of AWS, Azure, GCP, or bare-metal servers to provide **Anycast DNS, Global CDN, WAF, unmetered DDoS protection, Zero-Trust Access, R2 Object Storage (`$0` egress!), and Cloudflare Tunnels (`cloudflared`)**.
* **How it works:** Point your domain's nameservers to Cloudflare ("orange cloud" proxy); traffic hits Cloudflare's 330+ global edge cities first—blocking DDoS/bots, serving cached assets, terminating TLS (`Full (Strict)`), and forwarding clean traffic to your AWS ALB / EKS Ingress / private server (even via outbound-only **Cloudflare Tunnel**!).
* **Real-world production use:** Used across startups & enterprises to cut AWS CloudFront/NAT/WAF/egress bills dramatically, protect admin UIs (`Argo CD`, `Grafana`, `Jenkins`) behind **Cloudflare Access (SSO)**, and store media/backups in **Cloudflare R2** with **`$0` egress fees**.
* **Cost:** **Free Plan is `$0/month`** (unlimited unmetered DDoS + DNS + CDN + 50 Zero-Trust seats + 10 GB R2 free!); **Pro is `$20/month`** (managed WAF rules), **Business is `$200/month`**.

---

## 1. Why Senior DevOps Teams Love Cloudflare
1. **Unmetered DDoS Protection (Even on Free Plan!):** Unlike AWS/GCP where a massive DDoS can cause surprise egress bills or WAF request charges, Cloudflare absorbs L3/L4/L7 DDoS at `$0` extra cost.
2. **Cloudflare Tunnels (`cloudflared`) + Zero Trust Access:** Expose internal Kubernetes tools (`argocd.company.com`, `grafana.company.com`) with **zero open firewall ports (`80`/`443` closed)**—authenticated by Google/GitHub SSO at Cloudflare's edge!
3. **Cloudflare R2 (S3-Compatible, `$0` Egress):** `$0.015/GB-month` storage and **`$0.00/GB` egress** (compared to AWS S3's `$0.09/GB` egress!).

---

## 2. Production Best Practice (`Full (Strict)` SSL)
Always set Cloudflare SSL/TLS mode to **`Full (Strict)`** (with an ACM / Let's Encrypt / Cloudflare Origin cert on your ALB or NGINX Ingress) so traffic is encrypted end-to-end—never use `Flexible`!

---

## 3. What Is the Cost?
* **Free:** **`$0/mo`** (DNS, CDN, unmetered DDoS, Tunnels, 50 Zero-Trust users).
* **Pro / Business:** `$20/mo` / `$200/mo` (OWASP Managed WAF, advanced rate limiting, 100% uptime SLA on Business).
* **R2 Object Storage:** `$0.015/GB-month` + **`$0` egress** (10 GB/mo free).
