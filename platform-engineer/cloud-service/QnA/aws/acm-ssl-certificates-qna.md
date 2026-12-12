# AWS Certificate Manager (ACM) SSL/TLS Q&A

**Provider:** AWS (`us-east-2` / Ohio)  
**Topic:** Wildcard ACM SSL Certificate (`shumon.site` / `*.shumon.site`), DNS Validation (`CNAME`), Free Auto-Renewal, TLS Policies (`ELBSecurityPolicy-TLS13-1-2-2021-06`), and ALB Termination

---

## Q1: What is AWS Certificate Manager (ACM), how does DNS validation and auto-renewal work, explain how our `*.shumon.site` certificate works with `voiceseek-prod-alb`, how can I easily understand it, and how is it used in real-world production?

### Short Summary

**AWS Certificate Manager (ACM)** issues, hosts, and **automatically renews public SSL/TLS certificates for `$0.00`** on AWS load balancers and CDNs. For VoiceSeek, we attached your existing issued wildcard certificate (`arn:aws:acm:us-east-2:043699392309:certificate/e6fc8712-45f4-45dc-8948-db01464c5246`, covering **`shumon.site`** and **`*.shumon.site`**) directly to **`voiceseek-prod-alb`'s `HTTPS:443` listener** using `ELBSecurityPolicy-TLS13-1-2-2021-06`.

---

### Detailed Explanation

#### 1. Easy Mental Model: The Airport Passport Issued & Renewed by AWS

* **Old Manual Way (Certbot / Paid `.crt` Files):** Every 90 days (or every year), someone had to manually run Certbot on EC2, copy private keys onto servers, reload Nginx, and panic when someone forgot and the site showed a scary red *"Your connection is not private"* warning!
* **ACM Way:** AWS acts as your trusted Certificate Authority (`Amazon Trust Services`):
  * You prove you own `shumon.site` **once** by adding one special `CNAME` record in Namecheap (`_04431f5d025a...` → `_6c335f5b1d1aff9e6e3aa6e464571556.wzccmgtwzk.ac...`).
  * AWS holds the private key securely inside ACM (nobody — not even root — can download or leak it!) and **renews the certificate automatically before expiry forever** for `$0.00`.

---

#### 2. How ACM Works Under the Hood With `voiceseek-prod-alb`

1. **Wildcard SAN (`shumon.site` + `*.shumon.site`):**
   * Because the cert includes `*.shumon.site`, a **single** certificate covers `voiceseek.shumon.site`, `api.shumon.site`, `staging.shumon.site`, etc.
   * *(Note: `*.shumon.site` covers 1 subdomain level only — it covers `voiceseek.shumon.site`, NOT `a.b.shumon.site`!)*
2. **Regional Scope (`us-east-2` vs. `us-east-1`):**
   * An ACM cert attached to an **ALB** **must** live in the **same region as the ALB** (`us-east-2` Ohio).
   * If you ever put **Amazon CloudFront** in front later, CloudFront strictly requires an ACM cert in **`us-east-1` (N. Virginia)** because CloudFront is a global edge service!
3. **TLS Security Policy (`ELBSecurityPolicy-TLS13-1-2-2021-06`):**
   * Enforces modern **TLS 1.3 and TLS 1.2** ciphers while rejecting obsolete weak protocols (`TLS 1.0`, `TLS 1.1`, `SSLv3`) that fail security compliance scans.
4. **TLS Termination at ALB:**
   * Browser ↔ ALB uses strong **HTTPS (443)** (`ACM cert`).
   * ALB ↔ EC2 (`frontend`/`backend`) uses plain HTTP inside the locked-down private VPC (`10.0.x.x`), keeping Nginx/Node simple and fast.

---

#### 3. How ACM Is Used in Real-World Production

* **Multi-Domain SNI on One ALB:** One ALB `HTTPS:443` listener supports up to **25 ACM certificates** via SNI (Server Name Indication), letting one ALB serve multiple branded customer domains (`app.brand1.com`, `app.brand2.com`).
* **End-to-End Encryption in Strictly Regulated Environments (PCI/HIPAA):** Even inside the VPC, compliance teams sometimes configure HTTPS between ALB → EC2 using self-signed certs on Nginx (since ALB ignores self-signed backend certs and still validates the public ACM cert to clients).

---

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — Never Delete the `_...` Validation CNAME in Namecheap:**
  * Beginners see `_04431f5d025a...` in DNS and think it's junk from setup. If you delete it, **ACM automatic renewal fails** 60 days before expiry and your site goes down with an expired cert!
* **Gotcha 2 — You Cannot Export an ACM Public Cert's Private Key:**
  * ACM public certificates can only be attached to AWS managed edges (**ALB, CloudFront, API Gateway**), never downloaded onto an EC2 Nginx server (`Let's Encrypt` is used only if an EC2 terminates TLS directly without ALB/CloudFront).
