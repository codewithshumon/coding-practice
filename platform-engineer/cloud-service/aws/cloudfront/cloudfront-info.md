# AWS CloudFront (Content Delivery Network)

## Short Summary (TL;DR)
* **What it is:** AWS's global **CDN (Content Delivery Network)** with 600+ Edge Locations worldwide that caches and accelerates static/dynamic content, terminates TLS (HTTPS) close to users, and blocks attacks at the edge with AWS WAF & Shield.
* **How it works:** Users connect to the nearest CloudFront Edge Location (low latency + HTTP/3); cache hits return immediately from the edge, while cache misses fetch from your **Origin** (private S3 bucket via OAC, or an ALB/EKS Ingress) over AWS's private backbone.
* **Real-world production use:** Serves React/Next.js frontends from private S3 buckets, caches public API responses/images, enforces custom domains + free ACM SSL certificates, and sits in front of ALBs with **AWS WAF** to block bots/DDoS before traffic reaches EKS.
* **Cost:** Billed by **outbound data transfer (`~$0.085/GB` in US/EU, `~$0.12–$0.17/GB` in Asia/SA) + HTTP/HTTPS requests (`$0.0075–$0.01` per 10,000 requests)**; **data transfer from S3/ALB/EC2 *into* CloudFront is `$0` (free)**—making CloudFront + S3 often *cheaper* than serving directly from S3!

---

## 1. What Is CloudFront?
**Amazon CloudFront** is a globally distributed reverse proxy and CDN. Instead of a user in Tokyo or London making a slow round-trip all the way to your `us-east-1` server for every JS bundle, image, or API call, CloudFront serves cached files from an Edge Location right in their city.

Key concepts:
* **Distribution:** Your CloudFront configuration (domains, SSL cert, origins, cache rules).
* **Origin:** The backend source of truth (S3 bucket, ALB, API Gateway, or custom HTTP server).
* **Edge Location & Regional Edge Cache:** Global PoPs that cache content close to users.
* **OAC (Origin Access Control):** Lets CloudFront read from a **100% private S3 bucket** (users cannot bypass CloudFront to hit S3 directly).

---

## 2. How Does It Work?
1. **DNS & TLS at the Edge:** User requests `https://app.example.com/logo.png` $\rightarrow$ Route 53 routes to the nearest CloudFront Edge Location $\rightarrow$ CloudFront terminates TLS using a **free AWS Certificate Manager (ACM)** certificate (must be in `us-east-1`).
2. **Cache Check:**
   * **Cache Hit (`X-Cache: Hit from cloudfront`):** Returned in ~10–30 ms from edge RAM/SSD—your origin server receives **zero** load!
   * **Cache Miss (`X-Cache: Miss from cloudfront`):** CloudFront fetches the file from your S3/ALB origin over AWS's high-speed private network, caches it based on `Cache-Control` / Cache Policy headers, and returns it to the user.
3. **Edge Logic & Security:** Optionally runs **CloudFront Functions** (lightweight JS at the edge for URL rewrites, SPA routing `/index.html`, security headers) and **AWS WAF** (rate limiting, SQLi/XSS/bot blocking).

---

## 3. How It Is Used in Real-World Production Apps
* **SPA / Static Site Hosting (S3 + CloudFront):** React/Vue/Vite builds sit in a private S3 bucket (`Block Public Access = ON`), served globally over HTTPS via CloudFront OAC with custom error pages (`403`/`404` $\rightarrow$ `/index.html` for client-side routing).
* **API + Edge Security Front Door:** CloudFront sits in front of an EKS ALB (`api.example.com`), absorbing DDoS attacks (AWS Shield Standard included free), enforcing AWS WAF rate limits, and caching `GET /products` for 60 seconds.
* **Signed URLs / Signed Cookies:** Serves paid/private videos or PDFs only to authenticated users.
* **Production Best Practices:**
  * Always use **OAC** (never make S3 buckets public).
  * Use **Managed Cache Policies** (`CachingOptimized` for static assets, `CachingDisabled` + `AllViewerExceptHostHeader` for dynamic APIs).
  * Invalidate cache on deploy (`aws cloudfront create-invalidation --paths "/*"`) or use hashed filenames (`app.a1b2c3.js`) so old files never stick.

---

## 4. What Is the Cost?
1. **Data Transfer Out (to Internet):**
   * US / Canada / Europe: `~$0.085/GB` (first 10 TB/month).
   * India / Asia-Pacific / South America: `~$0.11–$0.17/GB`.
   * **Huge savings:** Transfer **from S3, ALB, or EC2 into CloudFront is `$0.00/GB`!** (Serving directly from S3/EC2 costs `$0.09/GB`, so CloudFront is actually *cheaper* in US/EU while adding CDN + SSL + DDoS protection!)
2. **HTTP/HTTPS Requests:**
   * `~$0.0075`–`$0.01` per **10,000** HTTPS requests.
3. **Cache Invalidations:** First **1,000 paths/month are free**; `$0.005` per path after that (`/*` counts as 1 path!).
4. **ACM SSL Certificates & AWS Shield Standard (DDoS):** **`$0.00` (Free)**.
5. **CloudFront Functions:** `$0.10` per 1 million invocations (first 2 million/month free).

**Always-Free Tier (Permanent, not just 12 months):** **1 TB** of data transfer out, **10 million** HTTP/HTTPS requests, and **2 million** CloudFront Function invocations **every month for free**.
