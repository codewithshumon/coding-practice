# PgBouncer (PostgreSQL Connection Pooling)

## Short Summary (TL;DR)
* **What it is:** A lightweight, high-performance **connection pooler for PostgreSQL** (alongside **AWS RDS Proxy** and Azure Flexible Server's built-in PgBouncer).
* **How it works:** Sits between your Kubernetes/Serverless app Pods (`node-api`, `python-api`, `go-api`) and PostgreSQL, multiplexing **thousands of client connections** onto a small pool of real PostgreSQL server connections (using **Transaction Pooling** mode).
* **Real-world production use:** Prevents `FATAL: sorry, too many clients already` errors when HPA scales your APIs from 2 $\rightarrow$ 20 Pods during traffic spikes (without PgBouncer, 20 Pods × 20 pool connections = 400 connections, crashing a `db.t4g.micro` or `db.m6g.large`!).
* **Cost:** **PgBouncer OSS is `$0.00` (Free & Open Source, ISC)**; **AWS RDS Proxy** costs `~$0.015/vCPU-hour` (`~$11/mo` per vCPU minimum).

---

## 1. Why Does PostgreSQL Need PgBouncer?
PostgreSQL creates a **separate OS process** (~5–10 MB RAM + CPU context switching) for every client connection. Opening 500+ direct connections wastes RAM and degrades throughput; PgBouncer keeps real Postgres connections small (e.g., 20–50) while serving 1,000+ Pod connections effortlessly.

---

## 2. How Does It Work?
1. **Pooling Modes:**
   * **Transaction Pooling (Production Standard):** Assigns a real DB connection only for the duration of one SQL transaction (`BEGIN`...`COMMIT`), then immediately returns it to the pool for another Pod!
   * *(Note: With Prisma/SQLAlchemy in Transaction Pooling, disable prepared statements or use `?pgbouncer=true`.)*

---

## 3. How It Is Used in Real-World Production Apps
* **EKS Sidecar / Deployment:** Runs as a 2-replica HA Deployment inside `prod` (or via CloudNativePG / AWS RDS Proxy), sitting directly in front of RDS/Cloud SQL.

---

## 4. What Is the Cost?
* **PgBouncer (Self-Hosted on K8s):** **`$0.00` (Free)**.
* **AWS RDS Proxy:** `~$11+/month` per vCPU; **Azure Postgres Flexible Server:** PgBouncer built-in **`$0`**.
