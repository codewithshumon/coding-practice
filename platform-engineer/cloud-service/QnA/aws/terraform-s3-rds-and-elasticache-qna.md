# Terraform S3 Lifecycle, Bucket Keys, RDS PostgreSQL & ElastiCache Valkey Q&A

**Provider:** Terraform (`hashicorp/aws`) + `Amazon S3` / `Amazon RDS` / `Amazon ElastiCache (Valkey)`  
**Topic:** `bucket_key_enabled = true`, S3 Lifecycle `depends_on` Versioning, `aws_elasticache_replication_group` Cluster Mode Disabled for BullMQ, and Lab vs Production `deletion_protection` / `skip_final_snapshot`

---

## Q1: Why must `aws_s3_bucket_lifecycle_configuration` use `depends_on = [aws_s3_bucket_versioning.kms]` and `bucket_key_enabled = true`, why does ElastiCache Valkey use `aws_elasticache_replication_group` with Cluster Mode Disabled for BullMQ, and how do `deletion_protection` / `skip_final_snapshot` differ between labs and live production?

### Short Summary

Inside [`storage-data.tf`](file:///mnt/D/acoscale-company/voiceseek/infra/storage-data.tf#L34-L82), **`bucket_key_enabled = true`** tells S3 to derive short-lived bucket-level data keys from your KMS CMK instead of calling AWS KMS on every single object `PUT`/`GET`, cutting KMS API charges by **~99%**. Meanwhile, **`depends_on = [aws_s3_bucket_versioning.kms]`** guarantees S3 finishes enabling Bucket Versioning before Terraform submits a `noncurrent_version_expiration` rule.

For queues and WebSockets, **`aws_elasticache_replication_group`** (rather than `aws_elasticache_cluster`) is required to enable **KMS at-rest + TLS in-transit encryption (`rediss://`)** on **Valkey 8.0** while keeping **Cluster Mode Disabled** so BullMQ's multi-key Lua scripts run without `{hash_tag}` errors. Finally, **`deletion_protection`** and **`skip_final_snapshot`** toggle between safe lab teardown (`false` / `true`) and live customer protection (`true` / `false`).

---

### Detailed Explanation

#### 1. Easy Mental Model: The Master Key Badge + Valkey Single-Shelf vs Sharded Warehouse

* **`bucket_key_enabled = true` = Local Key Copier Inside S3:**
  * Without S3 Bucket Key, every 10 KB recording upload makes S3 run over to KMS (`$0.03 per 10,000 requests`). With `bucket_key_enabled = true`, S3 caches a temporary bucket key locally for a short window, cutting KMS API traffic by **up to 99%**.
* **Why `depends_on = [aws_s3_bucket_versioning.kms]`:**
  * Terraform creates independent resource blocks in parallel. Because `aws_s3_bucket_lifecycle_configuration` references `aws_s3_bucket.kms.id` directly (not the `versioning` resource), Terraform might send the lifecycle rule *before* versioning finishes enabling — causing AWS S3 to reject `noncurrent_version_expiration`. `depends_on` enforces strict ordering.
* **Cluster Mode Disabled (`aws_elasticache_replication_group`) = One Shared Shelf for BullMQ:**
  * Redis/Valkey **Cluster Mode Enabled** splits keys across multiple hash-slot shards (`MOVED` errors if a Lua script touches two keys on different shards). **BullMQ** runs atomic multi-key Lua scripts (`wait`, `active`, `delayed` keys together) — keeping **Cluster Mode Disabled** lets BullMQ work out of the box while still supporting `1` primary + `1` failover replica across AZs (`num_cache_clusters = 2` in prod)!
* **`deletion_protection` & `skip_final_snapshot` = Lab Sandbox vs Production Vault:**
  * **Study Lab (`terraform apply` → `destroy`):** `deletion_protection = false` + `skip_final_snapshot = true` lets `terraform destroy` wipe RDS cleanly with zero leftover snapshot storage bills.
  * **Real Production:** `deletion_protection = true` + `skip_final_snapshot = false` (plus `final_snapshot_identifier`) makes accidental `terraform destroy` fail safely and guarantees a final backup snapshot before any DB replacement.

---

#### 2. How `storage-data.tf` Works Under the Hood

1. **Unified KMS S3 Buckets (`for_each = local.kms_buckets`):**
   * Provisions `media` and `deploy_artifacts` with identical Public Access Block (`true` × 4), Versioning (`Enabled`), KMS CMK + Bucket Key, 7-day incomplete multipart upload cleanup, and 30-day noncurrent expiration (keeping the newest `5` versions on `deploy_artifacts` for zero-downtime rollbacks).
   * Routes `media` Server Access Logs into the separate SSE-S3 `vpc_flow_logs` bucket (`s3-access-logs/media/`) to avoid recursive PUT billing loops.
2. **RDS PostgreSQL 16 + Dynamic `voiceseek/prod/db` Secret:**
   * Launches `voiceseek-prod-db` inside `aws_db_subnet_group.main` (3 Isolated Data Subnets, `publicly_accessible = false`, `voiceseek-db-sg`).
   * Writes `aws_db_instance.postgres.address` & `.port` into `aws_secretsmanager_secret_version.db` so `fetch-secrets.sh` discovers the live DB hostname dynamically on first EC2 boot.
3. **ElastiCache Valkey (`aws_elasticache_replication_group.valkey`):**
   * Runs `valkey 8.0` (`default.valkey8`) on `cache.t4g.micro` inside `voiceseek-prod-cache-subnet-group` with `at_rest_encryption_enabled = true` (KMS) and `transit_encryption_enabled = true` (TLS).

---

#### 3. Explaining Everything We Configured (`storage-data.tf`)

| Resource / Setting | Exact Configuration | Why We Chose It |
|---|---|---|
| **KMS S3 Buckets (`for_each`)** | `media` + `deploy_artifacts`, `bucket_key_enabled = true` | ~99% lower KMS request cost; keeps 5 rollback versions on CI/CD bundles and never expires current objects. |
| **Media Access Logging** | `target_bucket = aws_s3_bucket.vpc_flow_logs.id`, `s3-access-logs/media/` | Separate SSE-S3 bucket prevents recursive logging loops and S3 access-logging KMS delivery failures. |
| **RDS PostgreSQL 16** | `db.t4g.micro`, `20`–`1000` GiB `gp3`, CMK encrypted, `iam_database_authentication_enabled = true` | Free-Tier compatible lab sizing with full production encryption, 7d backups, Performance Insights & CloudWatch logs. |
| **`voiceseek/prod/db` Secret** | `aws_secretsmanager_secret` + `secret_version` using `.address` | Eliminates manual copy-paste of RDS endpoints; matches `fetch-secrets.sh` JSON keys verbatim. |
| **ElastiCache Valkey `8.0`** | `aws_elasticache_replication_group`, `cache.t4g.micro`, `num_cache_clusters = 1`, TLS + KMS | `replication_group` unlocks KMS + TLS (`rediss://`) while Cluster Mode Disabled keeps BullMQ Lua scripts happy. |

---

#### 4. How S3, RDS & ElastiCache Are Managed in Real-World Production

1. **Separate Stateful Persistence From Stateless Compute Workspaces:**
   * Mature teams often put **RDS + S3 Media** in a separate Terraform root/state (`data/`) from EC2/EKS (`compute/`) with **`prevent_destroy = true`** lifecycle blocks so a compute refactor can never accidentally replace or destroy the production database!
2. **Environment Variable Overrides (`var.db_instance_class`, `var.db_multi_az`):**
   * Parameterizing `instance_class` and `multi_az` lets `staging` run single-AZ `db.t4g.micro` while `prod.tfvars` promotes it to `db.t4g.small` + `multi_az = true` + `deletion_protection = true` with zero code changes.
3. **Automated RDS Rotation & RDS Proxy:**
   * Paid production accounts place **Amazon RDS Proxy** (`aws_db_proxy`) between ASGs/EKS pods and RDS to pool thousands of short-lived app connections cleanly without exhausting PostgreSQL `max_connections`.

---

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — Forgetting `filter {}` or `depends_on` on S3 Lifecycle:**
  * Omitting `depends_on = [aws_s3_bucket_versioning.kms]` causes intermittent S3 lifecycle errors during fresh `apply`; omitting `filter {}` triggers AWS provider `5.x` deprecation warnings.
* **Gotcha 2 — Using `aws_elasticache_cluster` When TLS + KMS Are Needed:**
  * Standalone `aws_elasticache_cluster` does **not** support `at_rest_encryption_enabled` or `transit_encryption_enabled` for Redis/Valkey — you MUST use **`aws_elasticache_replication_group`** even for a 1-node cluster!
* **Gotcha 3 — Expiring Current Objects on `deploy-artifacts`:**
  * Only expire **`noncurrent_version_expiration`** (superseded versions) — expiring current objects breaks ASG scale-out or Instance Refresh weeks later with `404 NoSuchKey`.
