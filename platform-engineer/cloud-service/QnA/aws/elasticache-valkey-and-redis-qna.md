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
