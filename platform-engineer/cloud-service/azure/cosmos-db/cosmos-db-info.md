# Azure Cosmos DB

## Short Summary (TL;DR)
* **What it is:** Azure's globally distributed, multi-model **serverless NoSQL database** (the Azure equivalent of **AWS DynamoDB**), supporting NoSQL (SQL API), MongoDB, Cassandra, and PostgreSQL APIs with <10 ms latency.
* **How it works:** Data is partitioned by a **Partition Key**, billed in **Request Units (RU/s)** (Provisioned, Autoscale, or Serverless), and can replicate **active-active across multiple Azure regions** with 5 tunable consistency levels.
* **Real-world production use:** Global user profiles, IoT telemetry, real-time catalogs, shopping carts, and MongoDB-compatible backends without managing Mongo clusters.
* **Cost:** **Free Tier gives 1,000 RU/s + 25 GB permanently free** (1 per subscription); **Serverless** costs `$0.25` per million RUs + `$0.25/GB-mo`; **Provisioned** starts at `~$24/month` (400 RU/s).

---

## 1. What Is Azure Cosmos DB?
**Azure Cosmos DB** is Microsoft's flagship distributed NoSQL database, offering a 99.999% multi-region availability SLA and native APIs for JSON documents (`NoSQL`) and `MongoDB`.

---

## 2. How Does It Work?
1. **Request Units (RUs):** Every read/write/query consumes RUs (1 KB point read = 1 RU).
2. **Global Multi-Region Writes:** Turn on multi-region writes with one click so users in US, EU, and Asia all write locally in <10 ms.
3. **Private Endpoint + Entra ID RBAC:** Lock down to your VNet and authenticate via Managed Identity.

---

## 3. How It Is Used in Real-World Production Apps
* **Global Low-Latency Apps & MongoDB Replacement:** Teams migrating from self-hosted MongoDB use Cosmos DB for MongoDB (vCore or RU) for zero-ops scaling.
* **Production Best Practices:** Pick a high-cardinality **Partition Key** (`userId`, `tenantId`) to avoid hot partitions and unexpected RU bills.

---

## 4. What Is the Cost?
* **Always-Free Tier (1 per subscription):** **1,000 RU/s + 25 GB storage FREE** forever.
* **Serverless:** `$0` idle compute; `$0.25` per 1 million RUs + `$0.25/GB-month`.
* **Provisioned:** `~$24/month` per 400 RU/s (multiplied by number of regions if multi-region!).
