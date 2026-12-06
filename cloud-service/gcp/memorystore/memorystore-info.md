# Google Cloud Memorystore (Managed Redis & Valkey)

## Short Summary (TL;DR)
* **What it is:** GCP's fully managed, sub-millisecond in-memory **Redis / Valkey / Memcached** service (the GCP equivalent of **AWS ElastiCache** / **Azure Cache for Redis**).
* **How it works:** Runs inside your VPC via Private Services Access / Private Service Connect; **Standard Tier** maintains a primary + replica across two zones with automatic failover, TLS encryption, and IAM/AUTH protection.
* **Real-world production use:** Caches hot Cloud SQL queries, stores user sessions, and manages distributed rate limits and job queues for GKE and Cloud Run.
* **Cost:** **Basic Tier (1 GB, single node, no HA):** `~$35/month` (`$0.049/GB-hr`); **Standard Tier (1 GB, 2-node HA):** `~$48/month` (`$0.066/GB-hr` for `M1` 1–4 GB).

---

## 1. What Is Memorystore?
**Cloud Memorystore** gives you managed Redis/Valkey with zero server patching and seamless private VPC connectivity for GKE and Cloud Run.

---

## 2. How Does It Work?
1. **Basic vs. Standard Tier:** `Basic` is a single cache node (dev only); `Standard` adds cross-zone replication + automatic failover + read replicas.
2. **In-Transit Encryption & AUTH:** Enforces TLS and password/IAM authentication inside the VPC.

---

## 3. How It Is Used in Real-World Production Apps
* **Low-Latency Caching & Rate Limiting:** `node-api` / `python-api` in GKE connect to Memorystore over Private IP (`6379` TLS) to offload Cloud SQL reads.

---

## 4. What Is the Cost?
* **Basic Tier (`M1`, 1 GB):** `~$35/month`.
* **Standard Tier (`M1`, 1 GB HA):** `~$48/month` (scales per GB-hour).
* **1-yr / 3-yr CUDs:** Save ~20%–40%.
