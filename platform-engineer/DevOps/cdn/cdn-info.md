# CDN (Content Delivery Network & Edge Caching)

## Short Summary (TL;DR)
* **What it is:** A globally distributed network of **edge servers (PoPs)** that caches static assets, terminates TLS close to users, absorbs DDoS traffic, and accelerates dynamic APIs.
* **How it works:** DNS routes users to the nearest edge PoP. On a **cache hit**, the edge serves instantly without touching your origin; on a **cache miss**, it fetches from origin (S3/ALB), caches per `Cache-Control` headers, and returns.
* **Real-world production use:** **Cloudflare**, **AWS CloudFront**, and **Fastly** serving React/Next.js builds, images, video, protecting origins with WAF/DDoS shielding, and running edge functions.
* **Cost:** **Cloudflare Free** includes unlimited bandwidth/CDN; **AWS CloudFront** includes **1 TB/month free egress**, then ~$0.085/GB.

---

## 1. What Is a CDN?
CDNs slash user latency (serving from 20ms away instead of 250ms across oceans), lower origin server load by 70–95%, and protect backends from traffic spikes and DDoS floods.

---

## 2. How Does It Work?
1. **Cache Headers:** `Cache-Control: public, max-age=31536000, immutable` for hashed assets (`app.a1b2c3.js`); `no-store` for private API JSON; `ETag` for revalidation.
2. **Cache Keys & Invalidation:** Configure which query strings/headers vary the cache; trigger invalidations (purges) only when non-hashed paths (`index.html`) change.
3. **Origin Security:** Lock S3 buckets with **OAC (Origin Access Control)** and restrict ALBs to CDN IP prefixes/secret headers so attackers cannot bypass the CDN/WAF.

---

## 3. How It Is Used in Real-World Production Apps
* **Full-Stack Edge:** Serve SPA/static files from private S3 + API proxy routes via CloudFront/Cloudflare on one unified domain (no CORS pain).

---

## 4. What Is the Cost?
* **Cloudflare Free Plan:** **`$0.00`**.
* **AWS CloudFront:** **1 TB/mo always free**, then pay-per-GB + requests.
