# EKS Step 5 — Mini-Step 5.2: Create RDS PostgreSQL 16 & ElastiCache Valkey in Data Subnets

**Phase:** 1 (AWS Console + CLI) | **Folder:** `eks/step-05-data-tier-and-ecr/`  
**Cost:** RDS `db.t4g.micro` (`$0` Free Tier / `~$0.017/hr`) + ElastiCache `cache.t4g.micro` (`~$0.017/hr`)  
**Where to Go:** **`VPC → Security Groups`**, then **`RDS → Subnet groups / Databases`**, then **`ElastiCache → Subnet groups / Valkey caches`**  
**Previous:** [`01-create-ecr-repositories.md`](./01-create-ecr-repositories.md)  
**Next:** [`03-create-secrets-and-s3-media.md`](./03-create-secrets-and-s3-media.md)

---

## 1. Security Group & Subnet Groups
* **`voiceseek-eks-db-sg`** (inside `voiceseek-eks-vpc`):
  * Inbound **`PostgreSQL 5432`** & **`TCP 6379`** ONLY from `10.10.64.0/19`, `10.10.96.0/19`, `10.10.128.0/19` (or EKS Cluster SG + Node SG!).
* **DB Subnet Group:** `voiceseek-eks-db-subnet-group` (`3` Isolated Data Subnets `2a/2b/2c`).
* **Cache Subnet Group:** `voiceseek-eks-cache-subnet-group` (`3` Isolated Data Subnets `2a/2b/2c`).

## 2. Quick Reference Table — RDS PostgreSQL (`voiceseek-eks-db`)

| Field | Lab Value (AWS Free Plan Safe) | Paid Production Value |
|---|---|---|
| **Engine / Class** | `PostgreSQL 16` · `db.t4g.micro` (`Single-AZ`) | `db.t4g.small+` · **`Multi-AZ`** + **RDS Proxy** |
| **Storage / KMS** | `20 GiB gp3` · `alias/voiceseek-eks-kms` | Autoscaling `gp3` · KMS |
| **Public access** | **`No`** | **`No`** |
| **Initial database name** | **`voiceseek`** | `voiceseek` |
| **Backup retention** | **`0` days** *(Free Plan cap!)* | **`7`–`35` days** |
| **Performance Insights** | **Disabled** *(blocked on `.micro`!)* | **Enabled** (`db.t4g.small+`, 7d free) |

## 3. Quick Reference Table — ElastiCache Valkey (`voiceseek-eks-redis`)

| Field | Value | Why |
|---|---|---|
| **Engine / Cluster Mode** | `Valkey 8.0` · **Cluster Mode Disabled** | Required for **BullMQ** Lua scripts & Socket.IO adapter! |
| **Node type / Replicas** | `cache.t4g.micro` · `0` replicas *(Prod: `1+` Multi-AZ)* | Low lab cost |
| **Encryption** | **At-rest KMS (`alias/voiceseek-eks-kms`)** + **In-transit TLS Required** | Use `rediss://` URL! |

---

## 4. Verification & Immediate Next Step
Copy both `Available` endpoints (`rds_host`, `valkey_host`) and proceed to **[`03-create-secrets-and-s3-media.md`](./03-create-secrets-and-s3-media.md)**.
