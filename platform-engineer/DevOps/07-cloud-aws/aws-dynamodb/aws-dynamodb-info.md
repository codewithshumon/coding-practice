# AWS DynamoDB (Serverless NoSQL, Keys, GSIs & On-Demand)

## Short Summary (TL;DR)
* **What it is:** AWS's fully managed, serverless **key-value & document NoSQL database** delivering **single-digit millisecond latency** at virtually unlimited scale with zero servers to patch.
* **How it works:** Tables shard automatically by **Partition Key** (plus optional **Sort Key**), support secondary indexes (**GSI/LSI**), **TTL auto-expiry**, **DynamoDB Streams** (CDC events), and **On-Demand** or Provisioned capacity.
* **Real-world production use:** Sessions, rate-limit counters, shopping carts, idempotency keys, leaderboards, IoT/event metadata, and serverless APIs with Lambda (no VPC/connection-pool issues!).
* **Cost:** **Always-free tier: 25 GB storage + 25 WCU/RCU**; On-Demand ~$0.625 per million writes / ~$0.125 per million reads (varies by region).

---

## 1. DynamoDB vs RDS
* **Use RDS** for relational joins, ad-hoc SQL queries, complex transactions, and reporting.
* **Use DynamoDB** for predictable key-based access patterns, extreme burst scale, serverless Lambda integration, and zero-ops maintenance.

---

## 2. How Does It Work?
1. **Access-Pattern-First Design:** Model your partition/sort keys (and GSIs) around *how your app queries data*—there are **no SQL joins**!
2. **Capacity Modes:** Start with **`PAY_PER_REQUEST` (On-Demand)** for spiky/new apps (zero capacity planning!); switch to Provisioned + Auto Scaling for steady high-volume savings.
3. **Key Features:** Enable **Point-in-Time Recovery (PITR)**, **TTL** (free automatic deletion of expired sessions!), and a **free DynamoDB VPC Gateway Endpoint**.

---

## 3. How It Is Used in Real-World Production Apps
* **Modern Terraform Note:** Historically used for Terraform state locking—now Terraform S3 backend also supports native `use_lockfile = true`, simplifying new stacks!

---

## 4. What Is the Cost?
* **25 GB + 25 WCU/RCU Always Free**; scales cleanly from `$0.00/mo` up with traffic.
