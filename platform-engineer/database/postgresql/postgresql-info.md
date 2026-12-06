# PostgreSQL (Relational SQL Database)

## Short Summary (TL;DR)
* **What it is:** The world's most advanced open-source **object-relational SQL database (RDBMS)**—renowned for strict **ACID compliance**, MVCC concurrency, rich JSONB support, Row-Level Security (RLS), and extensions (`pgvector`, PostGIS).
* **How it works:** Stores normalized tables on disk with a **Write-Ahead Log (WAL)** for crash safety and streaming replication; uses **MVCC** (readers never block writers), B-Tree/GIN/GiST indexes, and connection pooling (**PgBouncer / RDS Proxy**) in production.
* **Real-world production use:** Primary transactional database for NestJS/FastAPI/Go/Spring Boot APIs (Smart Academy, Bazrin, VoiceSeek), Multi-AZ RDS/Cloud SQL/Azure Flexible Server deployments, and multi-tenant SaaS via **RLS**.
* **Cost:** **PostgreSQL OSS is `$0.00` (Free)**; managed cloud Postgres (AWS RDS, GCP Cloud SQL, Azure Flexible Server) runs `~$12–$15/mo` (micro dev) to `~$125–$260/mo` (production 2 vCPU / 8 GB Multi-AZ).

---

## 1. What Is PostgreSQL?
**PostgreSQL** is the default choice for modern production backends, combining rock-solid relational integrity (foreign keys, transactions) with NoSQL-style `JSONB` columns and vector search (`pgvector`).

---

## 2. How Does It Work?
1. **MVCC & WAL:** Every transaction writes to WAL first; multiple readers and writers run concurrently without locking entire tables.
2. **Indexing & Query Planning (`EXPLAIN ANALYZE`):** B-Tree for `=`/`<`/`>` queries, GIN for `JSONB`/full-text search, Partial Indexes (`WHERE deleted_at IS NULL`).
3. **Connection Pooling (Critical!):** Each Postgres connection uses ~5–10 MB RAM. Always put **PgBouncer** or **AWS RDS Proxy** in front of Postgres when scaling Kubernetes Pods!

---

## 3. How It Is Used in Real-World Production Apps
* **Managed Multi-AZ + Automated Backups:** Run on RDS / Cloud SQL / Azure Flexible Server with automated migrations (`Prisma` / `TypeORM` / `golang-migrate`), Read Replicas for analytics, and PITR backups.

---

## 4. What Is the Cost?
* **PostgreSQL Software:** **`$0.00` (Free)**.
* **Managed Cloud (RDS / Cloud SQL / Azure):** `~$12/mo` (dev) to `~$250/mo` (Multi-AZ HA).
