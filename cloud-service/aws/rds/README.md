# AWS RDS (Relational Database Service)

## Short Summary (TL;DR)
* **What it is:** AWS's managed relational SQL database service supporting **PostgreSQL**, **MySQL**, **MariaDB**, **Oracle**, **SQL Server**, and **Amazon Aurora**—AWS handles provisioning, OS/DB patching, automated backups, and failover.
* **How it works:** Runs database instances inside **private VPC subnets**; in production, **Multi-AZ** keeps a synchronous standby replica in a second Availability Zone and automatically fails over DNS in ~60 seconds if the primary fails.
* **Real-world production use:** Primary transactional database for e-commerce orders, user accounts, SaaS tenants, and financial records, accessed by backend APIs (via **RDS Proxy** for connection pooling) with Read Replicas for heavy analytics/read traffic.
* **Cost:** Billed by **instance hours + EBS storage + backup storage + cross-AZ/egress traffic**; Multi-AZ doubles the instance + storage cost (`db.t4g.micro` Single-AZ ≈ `~$12/mo`, `db.m6g.large` Multi-AZ ≈ `~$250+/mo`).

---

## 1. What Is RDS?
**Amazon Relational Database Service (RDS)** gives you managed SQL databases without having to SSH into Linux servers to configure replication, disk snapshots, point-in-time recovery, or security patches.

Key options:
* **Engines:** PostgreSQL (most popular for modern apps), MySQL, MariaDB, SQL Server, Oracle, and **Aurora** (AWS's cloud-native, faster MySQL/Postgres-compatible engine).
* **Multi-AZ:** Automatic high availability across 2 Availability Zones (or 3 AZs with Multi-AZ DB Cluster).
* **Read Replicas:** Asynchronous copies that offload heavy `SELECT` queries from the primary writer database.

---

## 2. How Does It Work?
1. **Private Networking:** You place RDS in **isolated/private DB subnets** with `PubliclyAccessible = false`. Its Security Group allows port `5432` (Postgres) or `3306` (MySQL) **only** from your EKS/EC2 app Security Groups.
2. **Multi-AZ Failover:** Every write goes synchronously to the primary DB and the standby DB in another AZ. If the primary fails or undergoes maintenance, AWS flips the internal DNS CNAME to the standby automatically.
3. **Backups & Point-in-Time Recovery (PITR):** AWS takes daily automated snapshots and ships transaction logs to S3 every 5 minutes—letting you restore your database to **any exact second** in the last 1–35 days.
4. **Connection Pooling (RDS Proxy):** Sits between Lambda/K8s Pods and RDS to reuse database connections and speed up failover.

---

## 3. How It Is Used in Real-World Production Apps
* **Core OLTP Backend Store:** Node/Python/Go APIs in EKS connect to RDS PostgreSQL for ACID transactions (payments, auth, inventory).
* **Zero-Secret Auth (or Secrets Manager Rotation):** Store DB credentials in **AWS Secrets Manager** with automatic 30-day rotation (or use **IAM Database Authentication**).
* **Read/Write Splitting:** Write traffic goes to the primary endpoint; reporting dashboards and search APIs hit a **Read Replica** endpoint.
* **Production Best Practices:**
  * Always enable **Encryption at Rest (KMS)** at creation time (cannot be turned on later without snapshot copy).
  * Enable **Deletion Protection** (`deletion_protection = true` in Terraform) so an accidental `terraform destroy` or console click cannot wipe production data.
  * Never put RDS in a public subnet.

---

## 4. What Is the Cost?
RDS cost has **4 main parts**:
1. **DB Instance Hours:**
   * `db.t4g.micro` (2 vCPU, 1 GB RAM, Single-AZ): `~$12/mo` (dev/test only).
   * `db.m6g.large` (2 vCPU, 8 GB RAM, Single-AZ): `~$125/mo` $\rightarrow$ **Multi-AZ doubles it to `~$250/mo`**.
   * **Reserved Instances (1-year / 3-year):** Save **~30%–60%** for 24/7 production databases.
2. **Storage (`gp3` / `io1`):** `gp3` SSD is `~$0.115/GB-month` (doubled in Multi-AZ).
3. **Backup Storage:** Automated backups up to `100%` of your provisioned DB size are **free**; extra snapshots cost `~$0.095/GB-month`.
4. **RDS Proxy (optional):** `~$0.015/vCPU-hour` (`~$11/mo` per vCPU minimum).

**Free Tier:** 750 hours/month of `db.t3.micro` or `db.t4g.micro` (Single-AZ) + 20 GB `gp2` storage + 20 GB backups for the first 12 months.
