# Debezium CDC (Change Data Capture)

## Short Summary (TL;DR)
* **What it is:** An open-source distributed **Change Data Capture (CDC)** platform that streams every row-level `INSERT`, `UPDATE`, and `DELETE` directly from **PostgreSQL (`WAL`)** or **MySQL (`binlog`)** into **Kafka**, **Elasticsearch**, or **Redis** in real time.
* **How it works:** Instead of polling SQL tables with `SELECT * WHERE updated_at > ?` (which misses `DELETE`s and hammers the DB), Debezium reads the database's replication log (`pgoutput` / `binlog`) with near-zero DB overhead and emits ordered JSON events.
* **Real-world production use:** Syncs PostgreSQL product catalogs to **Elasticsearch** for instant search, invalidates **Redis** caches automatically on DB writes, powers the **Transactional Outbox** pattern, and streams live OLTP changes to analytics/data warehouses.
* **Cost:** **Debezium OSS (on Kafka Connect / Debezium Server) is `$0.00` (Apache-2.0)**; pay only for the lightweight Kafka Connect/Debezium Pod compute (or managed Confluent/AWS DMS).

---

## 1. Why Use Debezium CDC?
When an app writes to Postgres *and* needs to update Elasticsearch, Redis, or Kafka, writing to both in app code ("dual writes") causes silent data drift if one fails. **Debezium makes PostgreSQL the single source of truth** and reliably streams every committed change downstream.

---

## 2. How Does It Work?
1. **Initial Snapshot + Streaming:** Takes one consistent snapshot of existing rows, then streams live WAL/binlog events in milliseconds.
2. **Outbox Event Router:** Reads your `outbox` table and deletes processed rows cleanly—zero dual-write bugs.

---

## 3. How It Is Used in Real-World Production Apps
* **Search & Cache Sync:** Merchant updates a product price in Postgres $\rightarrow$ Debezium streams the change in <100 ms $\rightarrow$ Elasticsearch search index and Redis cache update automatically!

---

## 4. What Is the Cost?
* **Debezium OSS:** **`$0.00` (Free & Open Source)**.
