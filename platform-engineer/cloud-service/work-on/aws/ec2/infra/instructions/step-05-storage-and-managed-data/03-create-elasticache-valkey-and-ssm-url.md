# Step 5 — Mini-Step 5.3: Create ElastiCache Valkey & `/voiceseek/prod/redis-url` (`storage-data.tf`)

**Folder:** `instructions/step-05-storage-and-managed-data/`  
**Target File:** [`../../storage-data.tf`](../../storage-data.tf) (`L189-L239`)  
**Cost:** `cache.t4g.micro` Free-Tier eligible (750 hrs/mo)  
**Previous:** [`02-create-rds-postgres-and-db-secret.md`](./02-create-rds-postgres-and-db-secret.md)  
**Next:** [`../step-06-alb-launch-templates-and-asg/01-create-target-groups-and-internal-alb.md`](../step-06-alb-launch-templates-and-asg/01-create-target-groups-and-internal-alb.md)

---

## 1. What You Need to Do

1. Create `aws_elasticache_subnet_group.main` across the 3 Isolated Data Subnets.
2. Create `aws_elasticache_replication_group.valkey` (`engine = "valkey"`, `engine_version = "8.0"`, `default.valkey8`, `cache.t4g.micro`, `num_cache_clusters = 1`, `at_rest_encryption_enabled = true`, `kms_key_id = aws_kms_key.main.arn`, `transit_encryption_enabled = true`).
3. Publish `"rediss://${aws_elasticache_replication_group.valkey.primary_endpoint_address}:6379"` into **`aws_ssm_parameter.redis_url`** (`/voiceseek/prod/redis-url`).

---

## 2. Why We Are Doing It

* **`aws_elasticache_replication_group` Over `aws_elasticache_cluster`:** Only `replication_group` supports KMS at-rest + TLS (`rediss://`) in-transit encryption and Multi-AZ replicas later.
* **Cluster Mode Disabled:** Mandatory for **BullMQ** multi-key Lua scripts in NestJS without rewriting keys with `{hash_tag}` prefixes.
* **Dynamic `/voiceseek/prod/redis-url` SSM Param:** Lets `fetch-secrets.sh` discover freshly generated ElastiCache endpoints automatically on every `terraform apply`.

---

## 3. What Will Happen After Doing It

* Valkey `8.0` runs TLS-encrypted on port `6379` inside Data Subnets, and Backend/Dialer instances fetch `REDIS_URL` automatically at boot.
