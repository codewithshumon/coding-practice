# Mini-Step T5: KMS S3 Buckets, RDS PostgreSQL 16 & ElastiCache Valkey

**Track:** Traditional EC2 Without Docker — Terraform IaC Blueprint (`ec2/infra/`)  
**Mini-Step:** `T5` of `T7`  
**Code Locations (Kept in Sync):**
- `/mnt/D/acoscale-company/voiceseek/infra/storage-data.tf`
- `/mnt/D/coding-practice/platform-engineer/cloud-service/work-on/aws/ec2/infra/storage-data.tf`  
**Previous:** [`04-iam-kms-and-secrets.md`](./04-iam-kms-and-secrets.md) (`iam-kms-secrets.tf`)  
**Next:** `06-alb-launch-templates-and-asg.md` (`alb-asg.tf`)

---

## Quick Reference Table (`storage-data.tf` Resources)

| Resource Block | What It Provisions | Key Production Practice |
|---|---|---|
| `aws_s3_bucket.kms` (`for_each`) + `public_access_block` + `versioning` + `sse` | 2 CMK-encrypted S3 buckets (`media`, `deploy_artifacts`; 3rd bucket `vpc_flow_logs` lives in `vpc.tf`) | Enables **`bucket_key_enabled = true`** (cuts KMS API calls by ~99%) + blocks all public access + enables versioning for rollback/recovery. |
| `aws_s3_bucket_lifecycle_configuration.kms` | Expires noncurrent versions after 30 days + aborts incomplete multipart uploads after 7 days + cleans delete markers | Keeps **`newer_noncurrent_versions = 5`** on `deploy_artifacts` for rollback, and never expires **current** deploy bundles (`404 NoSuchKey` protection)! |
| `aws_s3_bucket_logging.media` | Server access logging for `media` → `vpc_flow_logs` bucket (`s3-access-logs/media/`) | Logs to the separate SSE-S3 bucket (`AES256`) to avoid infinite logging loops and S3 access-logging KMS delivery failures. |
| `aws_db_subnet_group.main` + `aws_db_instance.postgres` | Isolated Data RDS PostgreSQL 16 (`db.t4g.micro`, `20`–`1000` GiB `gp3`, KMS encrypted, Performance Insights 7d) | `publicly_accessible = false`, locked to `voiceseek-db-sg`, `iam_database_authentication_enabled = true`. (`deletion_protection = false` & `skip_final_snapshot = true` for easy lab teardown — set `true`/`false` in live prod!) |
| `aws_secretsmanager_secret.db` + `secret_version.db` | Populates `voiceseek/prod/db` JSON (`host`, `port`, `dbname`, `username`, `password`) dynamically from `aws_db_instance.postgres` | Matches `fetch-secrets.sh` JSON schema 1:1 with zero manual endpoint copy-pasting! |
| `aws_elasticache_subnet_group.main` + `aws_elasticache_replication_group.valkey` | Valkey `8.0` (`cache.t4g.micro`, **Cluster Mode Disabled**, `6379`, KMS at-rest + TLS `rediss://`) | Uses `aws_elasticache_replication_group` with Cluster Mode Disabled so **BullMQ** multi-key Lua scripts work without `{hash_tag}` rewrites. |

---

## Deep Dive: Key Terraform & AWS Production Lessons in `storage-data.tf`

1. **Why `depends_on = [aws_s3_bucket_versioning.kms]` on S3 Lifecycle:**
   - AWS rejects `noncurrent_version_expiration` rules if S3 hasn't finished enabling Bucket Versioning yet. Adding `depends_on` enforces clean sequential creation.
2. **Why `deletion_protection = false` & `skip_final_snapshot = true` Have Comments:**
   - In real production, `deletion_protection = true` stops accidental `terraform destroy` from wiping customer data. In study labs where you run `terraform apply` → `terraform destroy` to stay at `$0.00/hr`, keeping `false` / `true` avoids `terraform destroy` blocking errors.
3. **Why Valkey Uses `aws_elasticache_replication_group` Instead of `aws_elasticache_cluster`:**
   - AWS ElastiCache requires `aws_elasticache_replication_group` (not standalone `aws_elasticache_cluster`) to enable **`at_rest_encryption_enabled`**, **`transit_encryption_enabled` (TLS)**, and smooth Multi-AZ scaling from `1` node → `2`+ nodes later.
4. **Note About RDS Proxy:**
   - Just like our console walkthrough notes in `step-04`, AWS Free Plan sandbox accounts often restrict RDS Proxy creation (`InvalidParameterValue` / plan limit), and `fetch-secrets.sh` connects over TLS directly to `voiceseek-prod-db` with `connection_limit=10`. In a paid AWS account, adding `aws_db_proxy` in `storage-data.tf` slots right in front of `aws_db_instance.postgres` using `voiceseek-rds-proxy-sg`!
