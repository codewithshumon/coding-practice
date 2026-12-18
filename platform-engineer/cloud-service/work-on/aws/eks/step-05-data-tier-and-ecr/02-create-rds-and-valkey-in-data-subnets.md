# EKS Step 5 — Mini-Step 5.2: Create RDS PostgreSQL 16 & ElastiCache Valkey in Isolated Data Subnets

**Folder:** `eks/step-05-data-tier-and-ecr/`  
**Cost:** RDS `db.t4g.micro` (`$0` Free Tier / `~$0.017/hr`) + ElastiCache `cache.t4g.micro` (`~$0.017/hr`)  
**Previous:** [`01-create-ecr-repositories.md`](./01-create-ecr-repositories.md)  
**Next:** [`03-create-secrets-and-s3-media.md`](./03-create-secrets-and-s3-media.md)

---

## 1. Security Group & Subnet Groups
* Create **`voiceseek-eks-db-sg`** inside `voiceseek-eks-vpc`:
  * Inbound **`TCP 5432`** & **`TCP 6379`** ONLY from the EKS Cluster Security Group / Node Security Group (`10.10.64.0/19`, `10.10.96.0/19`, `10.10.128.0/19` or SG reference!).
* DB Subnet Group: `voiceseek-eks-db-subnet-group` (3 Isolated Data Subnets `2a/2b/2c`).
* Cache Subnet Group: `voiceseek-eks-cache-subnet-group` (3 Isolated Data Subnets `2a/2b/2c`).

## 2. Database & Cache Settings (AWS Free Plan Safe!)
* **RDS PostgreSQL (`voiceseek-eks-db`):** `PostgreSQL 16`, `db.t4g.micro`, `Single-AZ` *(Paid Prod: `Multi-AZ` + `db.t4g.small` + `RDS Proxy`)*, `20 GiB gp3`, `alias/voiceseek-eks-kms`, `Public access = No`, `Initial DB = voiceseek`, **`Backup retention = 0`** *(Free Plan limit; Prod: `7–35`)*, **`Performance Insights = Disabled`** *(`.micro` limit)*.
* **ElastiCache Valkey (`voiceseek-eks-redis`):** `Valkey 8.0`, **Cluster Mode Disabled** *(required for BullMQ Lua scripts!)*, `cache.t4g.micro`, `0` replicas *(Prod: `1+` replica + Multi-AZ)*, `at-rest KMS` + `in-transit TLS Required`.

---

## 3. Verification & Next Step
Save both endpoints (`rds_host`, `valkey_host`) and proceed to **[`03-create-secrets-and-s3-media.md`](./03-create-secrets-and-s3-media.md)**.
