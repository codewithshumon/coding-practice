# Azure Cache for Redis / Azure Managed Redis

## Short Summary (TL;DR)
* **What it is:** Azure's fully managed, in-memory **Redis** cache service (the Azure equivalent of **AWS ElastiCache**).
* **How it works:** Runs Primary + Replica nodes inside your VNet (via **Private Endpoint** or VNet injection) with TLS enabled, automatic failover, and optional RDB/AOF persistence.
* **Real-world production use:** Caches hot PostgreSQL queries, stores user sessions, and coordinates distributed rate limits and job queues across AKS Pods.
* **Cost:** **Basic (`C0` 250 MB, no SLA):** `~$16/mo`; **Standard (`C1` 1 GB, 2-node HA):** `~$100/mo`; **Premium / Azure Managed Redis (Private Link + Persistence + Clustering):** starts at `~$250–$400+/mo`.

---

## 1. What Is Azure Cache for Redis?
**Azure Cache for Redis** (and newer **Azure Managed Redis**) provides sub-millisecond managed Redis caching with built-in High Availability and Microsoft Entra ID authentication.

---

## 2. How Does It Work?
1. **Standard / Enterprise HA:** Always runs a Primary and Replica node; if the Primary fails, the Replica takes over automatically.
2. **Private Networking:** Accessed over a **Private Endpoint** (`6380` TLS) from AKS Pods—never exposed to the public internet.

---

## 3. How It Is Used in Real-World Production Apps
* **Cache-Aside & Rate Limiting:** `node-api` / `python-api` store session state, JWT revocations, and API cache keys in Redis.
* **Production Best Practices:** Never use **Basic** tier in prod (no SLA, single node). Always enforce TLS (`6380`) and Private Endpoint.

---

## 4. What Is the Cost?
* **Basic (`C0` 250 MB, dev only):** `~$16/month`.
* **Standard (`C1` 1 GB, 2-node HA):** `~$100/month`.
* **Premium (`P1` 6 GB, Private Link + Persistence):** `~$415/month` (1-yr/3-yr reservations save ~35–55%).
