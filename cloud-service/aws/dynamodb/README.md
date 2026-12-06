# Amazon DynamoDB (Serverless NoSQL Database)

## Short Summary (TL;DR)
* **What it is:** AWS's fully managed, serverless **NoSQL key-value & document database** delivering **single-digit millisecond latency** at any scale—with zero servers, clusters, or storage sizes to manage.
* **How it works:** Data is stored in **Tables** partitioned across SSDs by a **Partition Key** (and optional **Sort Key**), automatically replicated across 3 AZs, with **On-Demand** (pay-per-request) or **Provisioned** capacity and **TTL** auto-expiration.
* **Real-world production use:** High-scale session stores, rate-limit counters, shopping carts, IoT/event metadata, serverless Lambda backends, and **Terraform state locking** (if using legacy S3 backend locking).
* **Cost:** **25 GB storage + 25 WCU + 25 RCU permanently FREE** (Always-Free Tier); On-Demand mode is `$0.00` when idle, **`$0.625` per million writes**, **`$0.125` per million reads**, and **`$0.25/GB-month`** storage.

---

## 1. What Is DynamoDB?
**Amazon DynamoDB** is a serverless NoSQL database built for predictable, ultra-low-latency lookups by key. Unlike RDS, there are no EC2 instances, no connection pools to exhaust, and no disk resizing.

---

## 2. How Does It Work?
1. **Primary Key Design:** Every item has a `Partition Key` (e.g., `user_id`) and optional `Sort Key` (e.g., `order_timestamp`).
2. **Scaling Modes:**
   * **On-Demand:** Scales instantly to millions of requests/sec; pay per read/write (`$0` when idle).
   * **Provisioned (+ Auto Scaling):** Pre-allocate Read/Write Capacity Units (cheaper for steady high traffic).
3. **DynamoDB Streams & Global Tables:** Streams emit change events to Lambda (`CDC`); Global Tables replicate active-active across multiple AWS regions in under 1 second.

---

## 3. How It Is Used in Real-World Production Apps
* **Serverless APIs & Sessions:** Lambda/EKS APIs store user sessions, feature flags, or API rate-limit state with **TTL** (`expires_at` auto-deletes expired rows for free!).
* **Terraform State Locking:** Traditional Terraform S3 backends use a small DynamoDB table (`LockID`) so two engineers cannot run `terraform apply` simultaneously (though Terraform 1.10+ now also supports native S3 `use_lockfile = true`).
* **Production Best Practices:**
  * Enable **Point-in-Time Recovery (PITR)** on critical production tables.
  * Add a **DynamoDB Gateway VPC Endpoint (`$0`)** so private EKS Pods never pay NAT Gateway fees talking to DynamoDB.

---

## 4. What Is the Cost?
* **Always-Free Tier (Permanent):** **25 GB storage** + **25 Read/Write Capacity Units** (~200M requests/month free!).
* **On-Demand (`us-east-1`):**
  * Writes: `~$0.625` per 1 million WRUs.
  * Reads: `~$0.125` per 1 million RRUs.
  * Storage: `$0.25/GB-month`.
* **PITR Backups:** `$0.20/GB-month`.
