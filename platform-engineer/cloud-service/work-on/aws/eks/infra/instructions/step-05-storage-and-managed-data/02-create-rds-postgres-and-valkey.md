# Step 5 — Mini-Step 5.2: Create RDS PostgreSQL 16 & ElastiCache Valkey 8.2

**Folder:** `instructions/step-05-storage-and-managed-data/`  
**Target File:** `../../storage-data.tf`  
**Cost:** `db.t4g.micro` + `cache.t4g.micro` (Free-Plan eligible while running, `$0.00` when destroyed)  
**Previous:** [`01-create-s3-media-bucket-and-data-sg.md`](./01-create-s3-media-bucket-and-data-sg.md)  
**Next:** [`03-create-four-kms-secrets.md`](./03-create-four-kms-secrets.md)

---

## 1. What You Need to Do

Add to `storage-data.tf`:
* `aws_db_subnet_group.postgres` & `aws_elasticache_subnet_group.valkey` (using **only the 3 isolated data subnets**)
* `random_password.db` (generated automatically if `var.db_password == ""`, `special = false` so no URL-encoding bugs in `DATABASE_URL`!)
* `aws_db_instance.postgres`: `postgres` `16.16`, `db.t4g.micro`, `20 GiB gp3`, `storage_encrypted = true` (CMK), `publicly_accessible = false`, `backup_retention_period = 0`, `performance_insights_enabled = false`, `skip_final_snapshot = true`, `deletion_protection = false`
* `aws_elasticache_replication_group.valkey`: `valkey` `8.2`, `cache.t4g.micro`, Cluster Mode **Disabled**, `num_cache_clusters = 1`, `transit_encryption_enabled = true` (TLS required!), `at_rest_encryption_enabled = true` (CMK)

---

## 2. Why We Are Doing It

* **Prevents every Phase 1 Free-Plan pitfall:** `backup_retention_period = 0`, Performance Insights OFF, Extended Support OFF, and `special = false` password avoids `%` / `@` / `/` breaking PostgreSQL URI parsing!
* **TLS everywhere:** Both RDS (`sslmode=require` + `rds-ca-bundle` in Step 6) and Valkey (`rediss://`) encrypt traffic in transit inside the VPC.

---

## 3. What Will Happen After Doing It

* Managed PostgreSQL and Valkey come online inside isolated data subnets with zero public IPs.
