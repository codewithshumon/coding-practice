# Google Cloud SQL (Managed PostgreSQL & MySQL)

## Short Summary (TL;DR)
* **What it is:** GCP's fully managed relational database service supporting **PostgreSQL**, **MySQL**, and **SQL Server** (the GCP equivalent of **AWS RDS** / **Azure Flexible Server**)—handles patching, automated backups, PITR, and regional HA.
* **How it works:** Runs inside Google-managed infrastructure connected to your VPC via **Private Services Access** or **Private Service Connect (PSC)** (zero public IP!), with **Cloud SQL Auth Proxy** providing IAM-authenticated encrypted TLS tunnels automatically.
* **Real-world production use:** Primary OLTP database for GKE and Cloud Run (`node-api`, `python-api`, `go-api`) using **Cloud SQL Auth Proxy** sidecars (or Cloud Run's built-in Cloud SQL connector) and **Regional HA** failover.
* **Cost:** Billed by vCPU/RAM + SSD storage + backups (`db-f1-micro` ≈ `~$9/mo` dev; `db-custom-2-8192` 2 vCPU/8 GB ≈ `~$105/mo` Zonal $\rightarrow$ **doubled to `~$210/mo` for Regional HA**).

---

## 1. What Is Cloud SQL?
**Google Cloud SQL** (alongside **AlloyDB** for high-performance PostgreSQL) provides managed SQL databases with automatic storage expansion, PITR backups, and zero-config IAM + TLS connectivity via the **Cloud SQL Auth Proxy**.

---

## 2. How Does It Work?
1. **Private IP + Cloud SQL Auth Proxy:** Disable Public IP; GKE Pods run a tiny `cloud-sql-proxy` sidecar (using Workload Identity) or connect over Private IP with IAM DB auth.
2. **Regional HA:** Synchronous replication to a standby instance in a second zone; automatic ~60s failover.

---

## 3. How It Is Used in Real-World Production Apps
* **Cloud Run / GKE $\rightarrow$ Cloud SQL Postgres:** Enable **Regional HA**, **Point-in-Time Recovery (PITR)**, **Deletion Protection**, and **Query Insights** (built-in slow-query profiler!).

---

## 4. What Is the Cost?
* **Micro (`db-f1-micro`, dev only):** `~$9–$10/month`.
* **Production (`db-custom-2-8192`, 2 vCPU / 8 GB):** `~$105/mo` (Zonal) $\rightarrow$ **`~$210/mo` (Regional HA)**.
* **Storage:** SSD `~$0.17/GB-month` (doubled in HA); Backups: `~$0.08/GB-month`.
* **1-yr / 3-yr CUDs:** Save **25%–52%**.
