# AWS RDS (Managed Relational DBs, Multi-AZ, Backups & Proxy)

## Short Summary (TL;DR)
* **What it is:** AWS's managed SQL database service (**PostgreSQL, MySQL, MariaDB, Oracle, SQL Server** — plus **Aurora**) handling provisioning, OS patching, automated backups, point-in-time recovery, and HA failover.
* **How it works:** Runs inside **isolated private VPC subnets** (`DBSubnetGroup`), supports **Multi-AZ** synchronous standby failover (~60s RTO), **Read Replicas**, encrypted `gp3` storage, and **RDS Proxy** for connection pooling.
* **Real-world production use:** Offloading DB ops toil for production web apps—with `deletion_protection = true`, automated snapshots, Performance Insights, and secrets rotated via Secrets Manager.
* **Cost:** **`db.t4g.micro` ~$12–$15/mo** (750 hrs/mo free tier 12 mo Single-AZ); Multi-AZ doubles instance cost (~2x).

---

## 1. RDS vs Self-Managed DB on EC2/K8s
Self-hosting Postgres looks cheaper until your first corrupted disk, failed minor upgrade, or missing backup test. RDS buys reliable backups, PITR, and Multi-AZ failover out of the box.

---

## 2. How Does It Work?
1. **Multi-AZ vs Read Replica:**
   * **Multi-AZ:** High availability (**synchronous**, automatic DNS failover, standby cannot serve reads unless Multi-AZ DB Cluster/Aurora).
   * **Read Replica:** Read scaling (**asynchronous**, offloads analytics/reports).
2. **Connection Pooling (`RDS Proxy` / PgBouncer):** Crucial for **AWS Lambda** or spiky K8s deployments so hundreds of ephemeral containers don't exhaust Postgres `max_connections`!
3. **Never Public:** Set **`publicly_accessible = false`**, enable KMS encryption, backups (7–35d), and `deletion_protection = true` in prod.

---

## 3. How It Is Used in Real-World Production Apps
* **RDS Aurora / Serverless v2:** Choose Aurora for demanding scale/fast failover; standard RDS `t4g`/`r7g` for predictable, budget-friendly Postgres/MySQL.

---

## 4. What Is the Cost?
* **Dev (`db.t4g.micro` Single-AZ):** ~$12/mo (free tier 12 mo).
* **Prod (Multi-AZ `db.r7g.large`):** ~$350+/mo + storage (`$0.115/GB-mo`).
