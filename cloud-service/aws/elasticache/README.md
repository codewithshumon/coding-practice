# AWS ElastiCache (Managed Redis / Valkey)

## Short Summary (TL;DR)
* **What it is:** AWS's fully managed, sub-millisecond in-memory data store supporting **Valkey / Redis** and **Memcached**.
* **How it works:** Runs in-memory cache nodes inside **private VPC subnets** with Multi-AZ automatic failover (Primary + Replica nodes) and optional **ElastiCache Serverless** mode.
* **Real-world production use:** Caches frequent database queries (cutting RDS load by 80%+), stores user sessions/JWT blocklists, powers distributed rate-limiting across API Pods, and serves as a BullMQ/Celery job queue.
* **Cost:** Billed per node-hour (`cache.t4g.micro` ≈ `~$12/mo`, `cache.r6g.large` ≈ `~$180/mo` per node, doubled for Multi-AZ replicas) or Serverless (`$0.125/GB-hour` + ECPUs).

---

## 1. What Is ElastiCache?
**Amazon ElastiCache** gives you managed **Redis / Valkey** (most common—supports strings, hashes, sorted sets, pub/sub, persistence) or **Memcached** without managing failover, patching, or memory snapshots yourself.

---

## 2. How Does It Work?
1. **Private VPC Placement:** Lives in private subnets; Security Group allows port `6379` only from your EKS/EC2 app Pods.
2. **Replication & Auto-Failover:** In Multi-AZ mode, writes go to the Primary node and replicate asynchronously to Replica nodes in another AZ. If the Primary fails, a Replica is automatically promoted.
3. **Encryption & Auth:** Always enable **Encryption in Transit (TLS)**, **Encryption at Rest**, and **Redis AUTH / RBAC** in production.

---

## 3. How It Is Used in Real-World Production Apps
* **Cache-Aside Pattern:** `node-api` checks Redis first (`<1 ms`); on cache miss, queries RDS Postgres (`~10–50 ms`) and stores the result in Redis with a TTL (`EX 300`).
* **Shared Rate Limiting & Sessions:** Multiple `node-api` / `python-api` Pods share one Redis instance for consistent rate limits and session state.
* **Background Job Queues:** Powers BullMQ (Node.js) or Celery (Python).

---

## 4. What Is the Cost?
* **Node-Based:**
  * `cache.t4g.micro` (0.5 GB RAM): `~$11.50/month` per node (`~$23/mo` for 1 Primary + 1 Replica).
  * `cache.r6g.large` (13 GB RAM): `~$182/month` per node.
  * **Reserved Nodes (1-yr / 3-yr):** Save ~30%–55%.
* **ElastiCache Serverless:** `$0.125/GB-hour` stored + `$0.0034` per million ECPUs (great for spiky/dev workloads, pricier than reserved nodes for steady 24/7 traffic).

**Free Tier:** 750 hours/month of `cache.t2.micro` or `cache.t3.micro` for the first 12 months.
