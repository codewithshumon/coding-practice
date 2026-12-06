# Google Cloud CDN & Cloud Armor (Edge Caching + WAF)

## Short Summary (TL;DR)
* **What they are:** GCP's global **CDN (`Cloud CDN`)** and **Web Application Firewall / DDoS defense (`Cloud Armor`)** (the GCP equivalent of **AWS CloudFront + AWS WAF + Shield**)—both attach directly to **Cloud Load Balancing**!
* **How they work:** `Cloud CDN` caches static assets from GCS or GKE at 100+ Google Edge PoPs; `Cloud Armor` inspects every HTTP/HTTPS request at the edge, blocking L7 DDoS, SQLi, XSS, and rate-limit abusers before traffic reaches GKE/Cloud Run.
* **Real-world production use:** Accelerates React/Next.js frontends from private GCS buckets, caches public `GET` API responses, and protects APIs with Cloud Armor OWASP Top-10 rules + per-IP rate limiting.
* **Cost:** **Cloud CDN:** `~$0.02–$0.08/GB` cache egress (US/EU) + `$0.0075` per 10,000 requests; **Cloud Armor Standard:** **`$5/month` per policy + `$1/month` per rule + `$0.75` per million requests**.

---

## 1. What Are Cloud CDN & Cloud Armor?
Unlike AWS (where CloudFront is a separate distribution in front of ALB), in GCP **Cloud CDN** and **Cloud Armor** are checkboxes/policies attached straight onto your **Global Application Load Balancer**.

---

## 2. How Does It Work?
1. **Cloud CDN:** Caches responses with `Cache-Control` headers from GCS or GKE backends at Google's global edge.
2. **Cloud Armor:** Evaluates incoming requests against preconfigured OWASP ModSecurity rules (`sqli-v33-stable`, `xss-v33-stable`), rate-limiting (`throttle`/`rate_based_ban`), and geo-blocking—returning `403`/`429` at the edge.

---

## 3. How It Is Used in Real-World Production Apps
* **GKE + Cloud Armor:** Attach a `GCPBackendPolicy` or `BackendConfig` in GKE so every Ingress route is automatically protected by Cloud Armor rate limiting and OWASP rules.

---

## 4. What Is the Cost?
* **Cloud CDN:** `~$0.08/GB` (first 10 TB US/EU) + `$0.0075` per 10,000 cache lookups + `$0.004/GB` cache fill.
* **Cloud Armor Standard:** `$5/policy/month` + `$1/rule/month` + `$0.75` per 1M requests (Standard L3/L4 DDoS protection is free).
