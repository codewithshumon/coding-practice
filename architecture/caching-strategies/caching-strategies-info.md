# Caching Strategies (CDN, Redis & Stampede Prevention)

## Short Summary (TL;DR)
* **What it is:** Multi-layer data caching (**Browser $\rightarrow$ CDN (CloudFront) $\rightarrow$ Application In-Memory $\rightarrow$ Distributed Redis/Valkey**) to cut latency from 50–200 ms down to <5 ms and offload 80%+ of database reads.
* **How it works:** Uses **Cache-Aside (Lazy Loading)** for read-heavy DB queries, **Write-Through** for strict freshness, **TTL + Event-Based Invalidation** for consistency, and **Singleflight / Mutex Locks** to prevent Cache Stampedes.
* **Real-world production use:** Caching e-commerce product catalogs (Bazrin), user permissions/sessions, JWT blocklists, and rate-limit counters in **ElastiCache / Memorystore / Redis**.
* **Cost:** Dramatically **reduces total cloud cost**—a `$12–$48/mo` Redis cache often saves `$200+/mo` in RDS CPU scaling and Read Replicas!

---

## 1. Core Caching Patterns
1. **Cache-Aside (Most Common):** Check Redis $\rightarrow$ on **Hit**, return in `<1 ms`; on **Miss**, query Postgres, write to Redis with `EX <ttl>`, and return.
2. **Write-Through:** Write to cache and DB together (always fresh, slightly slower writes).
3. **Cache Stampede ("Thundering Herd") Prevention:** When a hot key expires and 1,000 requests hit Postgres simultaneously, use **mutex locking / singleflight** (only 1 request queries Postgres; 999 wait for the refreshed cache) or **jittered TTLs** (`300s + random(0..30s)`).

---

## 2. How It Is Used in Real-World Production Apps
* **Layered Caching:** Static assets & public GETs cached at **CloudFront CDN** (`s-maxage=60`); dynamic user/merchant data cached in **Redis**; DB protected from traffic spikes.

---

## 3. What Is the Cost?
* **CDN Caching:** Saves origin bandwidth & compute (CloudFront `$0` from S3/ALB origin).
* **Redis (`ElastiCache` / `Memorystore`):** `~$12–$100/mo` depending on RAM and HA.
