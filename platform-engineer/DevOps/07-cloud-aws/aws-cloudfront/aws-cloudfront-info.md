# AWS CloudFront (Global CDN, S3 OAC, WAF & Edge Caching)

## Short Summary (TL;DR)
* **What it is:** AWS's global **Content Delivery Network (CDN)** with 600+ edge locations that caches static/dynamic content close to users, terminates TLS, and shields origins from DDoS.
* **How it works:** Sits in front of **Origins** (private S3 buckets via **Origin Access Control / OAC**, ALBs, API Gateway), evaluates **cache behaviors** by URL path, applies **AWS WAF**, and returns cached responses in milliseconds.
* **Real-world production use:** Serving SPAs/media from locked-down S3, fronting public ALBs on `example.com` with free ACM certs (in `us-east-1`!), and absorbing DDoS with AWS Shield Standard.
* **Cost:** **Always Free Tier: 1 TB data transfer out + 10M HTTP/HTTPS requests/month!** (Then ~$0.085/GB depending on region).

---

## 1. Why Put CloudFront in Front of S3 & ALB?
CloudFront gives you HTTPS on S3 (S3 website endpoints are HTTP-only!), zero S3-to-CloudFront egress charges, faster global TTFB, and edge WAF/DDoS protection.

---

## 2. How Does It Work?
1. **Critical Gotcha:** TLS certificates attached to CloudFront **MUST be issued in `us-east-1`** (even if your app runs in `ap-southeast-1` or `eu-west-1`!).
2. **Cache Behaviors:** `/assets/*` → S3 (long TTL `immutable`), `/api/*` → ALB (`CachingDisabled` + forward auth/query/cookies).
3. **Origin Lock:** Use **OAC** on S3 (blocks all direct public S3 reads) and verify a secret custom header + AWS managed prefix list on ALB origins.

---

## 3. How It Is Used in Real-World Production Apps
* **Invalidations:** Use hashed filenames (`app.<hash>.js`) so only `index.html` ever needs invalidation (first 1,000 invalidation paths/mo are free!).

---

## 4. What Is the Cost?
* **1 TB/mo egress + 10M reqs/mo Always Free**; Origin S3 → CloudFront transfer is **`$0.00`**.
