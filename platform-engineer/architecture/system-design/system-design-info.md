# System Design (Scalability, High Availability & Reliability)

## Short Summary (TL;DR)
* **What it is:** The discipline of designing distributed software architectures that meet **scale, latency, availability (99.9%+ SLA), consistency, and cost** requirements under real-world failures.
* **How it works:** Combines **Load Balancing** (L4/L7), **Caching** (CDN + Redis cache-aside), **Database Scaling** (indexing, Read Replicas, Sharding, Connection Pooling), **Async Queues** (Kafka/SQS/RabbitMQ), **Rate Limiting**, and **Multi-AZ / Multi-Region Redundancy**.
* **Real-world production use:** Designing platforms like Bazrin (300+ merchants, POS, invoicing), Smart Academy (2,000+ students, real-time Socket.IO), or VoiceSeek (low-latency Go WebSockets + NestJS + Postgres + Redis) with zero single points of failure.
* **Cost:** Every architectural choice is a **cost vs. reliability trade-off** (e.g., Single-AZ RDS `$125/mo` vs Multi-AZ `$250/mo`; 99.9% = ~8.7 hrs downtime/yr vs 99.99% = ~52 mins/yr at 2x–3x infra cost).

---

## 1. Core System Design Building Blocks
1. **Traffic & Edge:** DNS (Route 53) $\rightarrow$ CDN + WAF (CloudFront) $\rightarrow$ Load Balancer (ALB/NGINX).
2. **Compute Scaling:** Stateless horizontal scaling (HPA / ASG / KEDA) across 2–3 Availability Zones.
3. **Data Layer:** Read/Write splitting (Primary + Read Replicas), Redis caching (`TTL` + invalidation), PgBouncer/RDS Proxy connection pooling.
4. **Async & Backpressure:** Offload slow work (PDFs, emails, webhooks) to SQS/RabbitMQ/Kafka + Rate Limiting (Token Bucket in Redis).

---

## 2. Key Reliability Math (Every Senior Engineer Knows)
* **99.9% ("Three Nines"):** Allowed downtime = `~43.8 min/month` (`~8.76 hrs/year`).
* **99.99% ("Four Nines"):** Allowed downtime = `~4.38 min/month` (`~52.6 min/year`).

---

## 3. How It Is Used in Real-World Production Apps
* **Designing for Failure:** Assume any Pod, AZ, or third-party API *will* fail—use `PodDisruptionBudget`, Multi-AZ DBs, idempotent payment webhooks, and graceful `SIGTERM` shutdowns.

---

## 4. What Is the Cost?
* **System Design** directly controls your cloud bill—good caching (Redis + CloudFront) and right-sized queries often cut RDS/compute costs by **50%+** before ever scaling hardware up.
