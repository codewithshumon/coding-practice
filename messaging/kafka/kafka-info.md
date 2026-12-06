# Apache Kafka (Distributed Event Streaming)

## Short Summary (TL;DR)
* **What it is:** The industry-standard **distributed event streaming platform**—handles millions of events per second with durable, append-only **Topics** and **Partitions** that can be replayed anytime.
* **How it works:** Producers write events to partitioned Topics across **Kafka Brokers** (coordinated by **KRaft**—no ZooKeeper needed in modern Kafka); **Consumer Groups** read partitions in parallel, tracking offsets so multiple independent services (billing, analytics, search) consume the same stream at their own pace.
* **Real-world production use:** Real-time order/POS event pipelines, Change Data Capture (**Debezium** from PostgreSQL), audit/clickstream ingestion, and microservice event buses at high throughput.
* **Cost:** **Apache Kafka & Strimzi (Kubernetes Operator) are `$0.00` (Apache-2.0)**; managed services (**AWS MSK**, **Confluent Cloud**) start at `~$150–$600+/mo` for 3-broker production clusters (Confluent Serverless scales down lower for dev).

---

## 1. What Is Apache Kafka?
Unlike traditional queues that delete messages upon consumption, **Kafka** is an immutable **commit log** stored on disk for a configured retention period (e.g., 7 days or forever), allowing new services or analytics jobs to replay past events.

---

## 2. How Does It Work?
1. **Topics, Partitions & Keys:** Messages with the same key (e.g., `merchant_id`) always land in the same **Partition**, guaranteeing strict **per-key ordering**.
2. **Consumer Groups:** Scaling consumers up to the number of partitions parallelizes processing automatically.
3. **Replication Factor = 3 (`min.insync.replicas = 2`):** Standard production durability across 3 AZs.

---

## 3. How It Is Used in Real-World Production Apps
* **Strimzi on Kubernetes / AWS MSK + Debezium:** Streams PostgreSQL `outbox` changes to Elasticsearch, analytics, and notification workers with KEDA scaling consumers on **Kafka Consumer Lag**.

---

## 4. What Is the Cost?
* **Kafka / Strimzi / Redpanda (Community):** **`$0.00` license**.
* **Managed (AWS MSK / Confluent Cloud):** `~$150–$600+/month` for HA 3-broker production clusters.
