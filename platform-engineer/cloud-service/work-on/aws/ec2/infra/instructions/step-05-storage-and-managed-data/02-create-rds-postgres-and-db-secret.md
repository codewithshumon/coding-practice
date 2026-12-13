# Step 5 — Mini-Step 5.2: Create RDS PostgreSQL 16 & `voiceseek/prod/db` Secret (`storage-data.tf`)

**Folder:** `instructions/step-05-storage-and-managed-data/`  
**Target File:** [`../../storage-data.tf`](../../storage-data.tf) (`L110-L187`)  
**Cost:** `db.t4g.micro` Free-Tier eligible (750 hrs/mo), `gp3` `~$0.115/GB/mo`  
**Previous:** [`01-create-kms-s3-buckets-and-lifecycles.md`](./01-create-kms-s3-buckets-and-lifecycles.md)  
**Next:** [`03-create-elasticache-valkey-and-ssm-url.md`](./03-create-elasticache-valkey-and-ssm-url.md)

---

## 1. What You Need to Do

1. Create `aws_db_subnet_group.main` across `[for s in aws_subnet.data : s.id]`.
2. Create `aws_db_instance.postgres` (`postgres` `16`, `db.t4g.micro`, `20`–`1000` GiB `gp3`, KMS encrypted, `publicly_accessible = false`, `voiceseek-db-sg`, `iam_database_authentication_enabled = true`, 7-day Performance Insights & CloudWatch log exports).
3. Create `aws_secretsmanager_secret.db` (`voiceseek/prod/db`) and `secret_version.db` populated dynamically with `aws_db_instance.postgres.address`, `.port`, `.db_name`, `username`, and `var.db_password`.

---

## 2. Why We Are Doing It

* **Zero Public Access:** Locked inside Isolated Data Subnets and `voiceseek-db-sg` so only Private App tiers reach port `5432`.
* **Dynamic `voiceseek/prod/db` Secret:** Automatically feeds the exact generated RDS endpoint into `fetch-secrets.sh` on boot without manual copy-paste.
* **Lab vs Production Safety:** Uses `deletion_protection = false` and `skip_final_snapshot = true` so `terraform destroy` works cleanly in study labs (flip to `true`/`false` in paid prod!).

---

## 3. What Will Happen After Doing It

* RDS PostgreSQL `16` boots privately in `us-east-2` and exposes its live endpoint through Secrets Manager and `outputs.tf`.
