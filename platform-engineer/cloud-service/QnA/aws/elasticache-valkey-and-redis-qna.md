# AWS ElastiCache, Valkey & Redis — Concept Q&A

---

## Q1: In my VoiceSeek app I am using Redis — should I choose Valkey or Redis OSS on AWS ElastiCache, and do I need to change any application code?

### Short Answer
* **Keep `Valkey`** on the AWS ElastiCache Console — **zero application code changes are required!**
* Your NestJS backend (`ioredis` `^5.11.1`, `bullmq` `^5.78.0`, `@nestjs/bullmq` `^11.0.4`) and Go dialer (`github.com/redis/go-redis/v9` `v9.23.0`) connect to **Valkey** using the exact same `REDIS_HOST`, `REDIS_PORT` (`6379`), `redis://` / `rediss://` URLs, commands, pub/sub, and Lua scripts.

---

### 1. Why Does Valkey Exist? (The Real-World Context)
* In **March 2024**, Redis Inc. changed open-source Redis from the BSD-3-Clause license to restrictive source-available licenses (RSALv2 / SSPLv1).
* Cloud providers and major engineering teams (**AWS, Google Cloud, Oracle, Ericsson, Snap**) forked the last open-source **Redis 7.2.4** codebase under the **Linux Foundation** and named it **Valkey** (BSD-3-Clause, truly open source).
* On AWS, **"Redis OSS"** on ElastiCache is frozen at older Redis `7.1` / `7.x`, whereas **Valkey (`7.2` / `8.x`)** receives active performance upgrades, multithreaded I/O improvements, and lower AWS pricing.

---

### 2. Why You Change ZERO Code in VoiceSeek
Both **Redis OSS** and **Valkey** speak the identical **RESP2 / RESP3** wire protocol on port **`6379`**:

| VoiceSeek Component | Observed Package | Compatible With Valkey? | Any Code Change Needed? |
|---|---|---|---|
| **NestJS Backend** (`backend/package.json`) | `ioredis` (`^5.11.1`) | **100% Yes** | **None** *(only pass TLS `tls: {}` / `rediss://` when Encryption in transit is enabled)* |
| **NestJS Job Queues** (`backend/package.json`) | `@nestjs/bullmq` (`^11.0.4`) + `bullmq` (`^5.78.0`) | **100% Yes** | **None** *(BullMQ Lua scripts, streams, and atomic pops behave identically — **as long as Cluster Mode is Disabled**!)* |
| **Go Dialer** (`dialer-service/go.mod`) | `github.com/redis/go-redis/v9` (`v9.23.0`) | **100% Yes** | **None** *(just enable `TLSConfig` when connecting with Encryption in transit)* |

> [!NOTE]
> **One harmless client warning you might see on Valkey 8:** Some versions of `ioredis` or `bullmq` check `INFO server` `redis_version` at startup. Valkey reports `redis_version` compatibility cleanly (and `valkey_version`), and `ioredis ^5.11.1` + `bullmq ^5.78.0` + `go-redis v9.23.0` work cleanly with Valkey. *(Only specialized paid Redis Enterprise modules like RedisSearch/RedisJSON differ — VoiceSeek doesn't use those.)*

---

### 3. Why Choose Valkey Over Redis OSS on AWS?
Right at the top of the AWS ElastiCache **Create Valkey cache** screen, AWS highlights the exact billing incentive:
1. **20% cheaper on Node-based clusters (`cache.t4g.micro`, etc.)** compared to ElastiCache for Redis OSS.
2. **33% cheaper on ElastiCache Serverless** (if ever used later).
3. **Better performance on `8.x`:** Improved memory efficiency per key and multi-threaded networking under high concurrency (great for Go Dialer rate limits & Socket.IO pub/sub).

---

### 4. The TWO Real-World Gotchas That Actually Matter (Not Valkey vs. Redis!)

1. **Gotcha #1 — `Cluster mode: Disabled` vs `Enabled` / `Serverless` (CRITICAL for BullMQ!):**
   * BullMQ executes multi-key Lua scripts across keys like `bull:calls:wait`, `bull:calls:active`, `bull:calls:id`.
   * In **Cluster Mode Enabled** (or **Serverless**), Redis/Valkey shards keys across multiple hash slots and throws **`CROSSSLOT Keys in request don't hash to the same slot`** unless every BullMQ queue prefix is wrapped in `{curly_braces}` (e.g., `prefix: '{bull}'`).
   * Choosing **Node-based cluster → `Cluster mode: Disabled`** gives you a single primary keyspace where BullMQ works 100% out-of-the-box with zero prefix hacks!
2. **Gotcha #2 — Encryption in Transit (TLS `rediss://`):**
   * Locally in Docker (`docker-compose.yml`), apps connect with plain `redis://localhost:6379`.
   * On AWS ElastiCache with **Encryption in transit = Enabled**, connections require TLS (`rediss://...:6379` / `tls: {}` in `ioredis` & `TLSConfig: &tls.Config{MinVersion: tls.VersionTLS12}` in `go-redis`).

---

## Q2: What is Amazon ElastiCache, how does it work, explain everything we configured for `voiceseek-prod-redis`, how can I easily understand it, and how is it used in real-world production?

### 1. What Is Amazon ElastiCache?
**Amazon ElastiCache** is a **fully managed, in-memory key-value caching & messaging service** supporting **Valkey** (open-source Redis fork), **Redis OSS**, and **Memcached**.
Unlike Amazon RDS (which persists structured SQL tables to SSD disk for `~5–20ms` queries), ElastiCache keeps data **directly inside RAM (memory)** so reads and writes happen in **sub-millisecond (`<1ms`) latency** at massive throughput.

---

### 2. Easy Analogy: How to Picture ElastiCache Effortlessly
Think of **RDS** vs. **ElastiCache** in a busy restaurant kitchen:
* **Amazon RDS (SSD Disk)** = **The Walk-In Freezer**: huge, permanent, organized, survives power outages, and safe for long-term records — but walking down to grab an ingredient takes `10–20` seconds every single time.
* **Amazon ElastiCache (RAM)** = **The Chef's Chilled Stainless-Steel Prep Counter right in front of the stove**: small (`0.5 GiB`) and volatile if unplugged, but grabbing chopped onions takes **`0.5 milliseconds`**! Chefs keep hot active orders, timers, and frequently used ingredients on the prep counter so nobody constantly walks to the freezer.

---

### 3. How Amazon ElastiCache Works Under the Hood
When we created `voiceseek-prod-redis`:
1. **In-Memory Engine (`Valkey 9.1.0`):** AWS launched a dedicated managed node (`cache.t4g.micro`, `0.5 GiB` RAM) running the Valkey daemon listening on **`TCP 6379`**.
2. **Private VPC Placement:** Its Elastic Network Interface (ENI) lives strictly inside your **`voiceseek-prod-cache-subnet-group`** (**Isolated Data Subnets** `2a`/`2b`/`2c`), unreachable from the public internet, gated by **`voiceseek-db-sg`** (`sg-0b9cabe5954c8ba2b`) and **`voiceseek-prod-data-nacl`**.
3. **TLS Termination + KMS Snapshots:** Every byte moving over the VPC wire is encrypted with **TLS (`Encryption in transit: Required`)**, and daily `.rdb` snapshots saved to AWS storage are encrypted with **`voiceseek-prod-kms`**.

---

### 4. Everything We Configured for `voiceseek-prod-redis` (Field by Field)

| Setting We Configured | Exact Value | Why We Configured It & Production / Interview Meaning |
|---|---|---|
| **Engine** | **`Valkey`** (`9.1.0`) | Linux Foundation open-source fork of Redis 7.2.4. Speaks identical RESP protocol to Redis (`ioredis`, `bullmq`, `go-redis`) at **~20% lower AWS cost**. |
| **Deployment Option** | **`Node-based cluster`** *(NOT `Serverless`)* | Lets us disable Cluster Mode, attach **`voiceseek-prod-cache-subnet-group`** & **`voiceseek-db-sg`**, and use Free Tier **`cache.t4g.micro`**. |
| **Creation Method** | **`Cluster cache`** *(NOT `Easy create`)* | Avoided `Easy create`'s expensive `cache.r8g.large` (`14.18 GiB`) × `3`-node default! |
| **Cluster Mode** | **`Disabled`** | **Critical for BullMQ:** Provides 1 single keyspace/shard so NestJS `bullmq` multi-key Lua scripts execute atomically without `CROSSSLOT` hash-tag errors. |
| **Name** | `voiceseek-prod-redis` | Matches VoiceSeek resource naming (`voiceseek-prod-*`). |
| **Node Type & Replicas** | **`cache.t4g.micro`** (`0.5 GiB`), **`0` replicas** (`Multi-AZ` off) | Free Tier eligible (`750 hrs/mo`). **In paid production:** enable **`Multi-AZ` + Auto-failover** with **`1`+ read replica** across `2a`/`2b` so Primary failure triggers automatic promotion without losing queue state. |
| **Port & Parameter Group** | `6379`, `default.valkey9` | Matches `voiceseek-db-sg` & Data NACL Rules `120`/`130` (`TCP 6379`). AWS's default Valkey/Redis parameter group uses **`volatile-lru` / `noeviction`** behavior safe for queues (never randomly evicting BullMQ job keys!). |
| **Subnet Group** | `voiceseek-prod-cache-subnet-group` | Pins the cache strictly into your **Isolated Data Subnets** (`10.0.160.0/21`, `168.0/21`, `176.0/21`). |
| **Monitoring** | `Standard monitoring` (`Free`) | Publishes 60-second CloudWatch metrics (`CPUUtilization`, `FreeableMemory`, `Evictions`, `CurrConnections`, `CacheHits`/`CacheMisses`) at `$0.00`. |
| **Encryption at Rest** | Enabled → **`voiceseek-prod-kms`** (`2c0f4c51-...`) | Encrypts disk swap & `.rdb` snapshots with your Customer Managed Key. |
| **Encryption in Transit** | **Enabled (`Required`)** | Forces TLS (`rediss://...:6379`) so nobody sniffing VPC packets can read tokens, job payloads, or phone numbers in plaintext. |
| **Access Control** | `No access control` | Network-layer isolation via `voiceseek-db-sg` + TLS protects port `6379` cleanly (in ultra-regulated PCI/HIPAA prod, add **Redis AUTH / RBAC Users** stored in Secrets Manager). |
| **Security Group** | **`voiceseek-db-sg`** (`sg-0b9cabe5954c8ba2b`) | Only **`voiceseek-backend-sg`** and **`voiceseek-dialer-sg`** can open TCP `6379` — Frontend & Internet are blocked. |
| **Automatic Backups** | Enabled (`1` day retention) | Keeps 1 daily `.rdb` snapshot (Free Tier includes 1 snapshot free per cluster) for disaster recovery of BullMQ pending jobs. |
| **Auto Upgrade Minor Versions** | Enabled | Automatically applies Valkey minor security patches during maintenance windows. |
| **Tags** | `Name`, `Environment=prod`, `Project=voiceseek`, `Tier=data` | FinOps cost attribution & teardown tracking. |

---

### 5. How ElastiCache Is Used in Real-World Production (Including VoiceSeek!)
1. **Background Job Queues (`BullMQ` in NestJS):** Campaign batching, webhook retries, and delayed outbound call scheduling rely on Redis/Valkey lists, sorted sets, and Lua scripts. *(Important production rule: queue instances should use `maxmemory-policy = noeviction` so memory pressure returns an error instead of silently deleting queued jobs!)*
2. **Real-Time Pub/Sub & WebSockets (`Socket.IO` Redis Adapter):** When VoiceSeek scales to 2+ Backend EC2 instances behind an ALB, a WebSocket event emitted on EC2 #1 reaches a browser connected to EC2 #2 via Valkey Pub/Sub.
3. **Distributed Rate Limiting & Concurrency Locks (`Go Dialer`):** Atomic `INCR` + `EXPIRE` and distributed semaphore counters ensure concurrent outbound calls stay within telephony trunk limits (`dialer-concurrency`) across multiple Go Dialer EC2 instances.
4. **Database Read Caching (Cache-Aside Pattern):** Caching hot JWT blacklists, tenant config, and `GET` responses slashes RDS CPU load by 70–90%.
