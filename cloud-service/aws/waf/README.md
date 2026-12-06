# AWS WAF (Web Application Firewall)

## Short Summary (TL;DR)
* **What it is:** A Layer-7 Web Application Firewall that inspects incoming HTTP/HTTPS requests at **CloudFront**, **ALB**, or **API Gateway** and blocks malicious traffic before it reaches your backend servers.
* **How it works:** Evaluates every request against a **Web ACL** containing AWS Managed Rule Groups (SQL injection, XSS, known bad IPs, bot control) and custom rules (rate limiting per IP, geo-blocking), returning `403 Forbidden` for blocked requests.
* **Real-world production use:** Stops credential-stuffing bots, Layer-7 DDoS/HTTP floods, SQLi/XSS exploit scanners, and enforces IP allowlists on admin panels (`argocd`, `jenkins`) before traffic ever hits EKS Pods.
* **Cost:** **`$5/month` per Web ACL** + **`$1/month` per rule** + **`$0.60` per 1 million requests** inspected (AWS Managed Rules are free, except Bot Control/Fraud Control).

---

## 1. What Is AWS WAF?
**AWS WAF** filters malicious HTTP/HTTPS traffic at the edge before your Node/Python/Go APIs spend CPU or database connections processing it.

---

## 2. How Does It Work?
1. **Attach:** Attach a **Web ACL** to CloudFront (global) or ALB / API Gateway (regional).
2. **Inspect:** On every request, WAF inspects headers, URI path, query string, body (up to 8–64 KB), and client IP against ordered rules:
   * **AWS Managed Core Rule Set (CRS):** Blocks common OWASP Top 10 attacks (SQLi, XSS, LFI, Log4j).
   * **Rate-Based Rules:** Automatically blocks any IP exceeding e.g. `100` requests in 5 minutes (much stronger than NGINX's per-pod `limit-rps`!).
   * **Geo / IP Match:** Block specific countries or restrict `/admin` to corporate VPN IPs.
3. **Action:** `Allow`, `Block` (403), `Count` (dry-run logging mode!), or `CAPTCHA` / `Challenge`.

---

## 3. How It Is Used in Real-World Production Apps
* **EKS Protection:** Attached to CloudFront or ALB so EKS Pods only receive clean, rate-limited traffic.
* **Safe Rollout with `Count` Mode:** Engineers deploy new WAF rules in **`Count` mode** first for 48 hours, inspect CloudWatch/S3 WAF logs for false positives on real user traffic, and then switch to **`Block` mode**.
* **Production Best Practices:**
  * Always pair **AWS Managed `AWSManagedRulesCommonRuleSet` + `AWSManagedRulesAmazonIpReputationList` + a Rate-Based Rule**.
  * Send WAF logs to S3/CloudWatch Logs for security incident investigation.

---

## 4. What Is the Cost?
* **Web ACL:** **`$5.00/month`** each.
* **Rules:** **`$1.00/month`** per rule/rule-group inside the Web ACL (e.g., 5 rules = `$5/mo`).
* **Request Processing:** **`$0.60` per 1 million requests**.
* **Bot Control (optional add-on):** `$10/month` + `$1.00` per million requests (after 10M free/mo).
* *(Typical small production setup: ~$10–$20/month.)*
