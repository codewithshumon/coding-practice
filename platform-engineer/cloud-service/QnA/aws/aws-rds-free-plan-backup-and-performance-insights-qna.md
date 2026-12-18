# AWS RDS Free Plan Backup Retention & Performance Insights Q&A

**Services:** Amazon RDS (PostgreSQL 16), Terraform (`v1.10.5`)  
**Topic:** `FreeTierRestrictionError` on `backup_retention_period`, Why `db.t4g.micro` Disallows Performance Insights, and Idempotent Terraform Resume After Partial `apply` Failures

---

## Q1: Why did `aws_db_instance.postgres` fail with `FreeTierRestrictionError`, and what does `backup_retention_period = 0` change?

### Short Summary

AWS Free Plan sandbox accounts enforce strict service limits to prevent unexpected snapshot/backup charges — including capping RDS **`backup_retention_period` at `0` days**. Because our Terraform config initially specified **`backup_retention_period = 7`**, AWS RDS rejected `CreateDBInstance` with HTTP `400 FreeTierRestrictionError`. Changing `backup_retention_period = 0` in `storage-data.tf` fits inside Free Plan limits while keeping **KMS encryption**, **CloudWatch logs (`postgresql`, `upgrade`)**, **IAM auth**, and **private isolated data subnets** enabled.

---

### Detailed Explanation

#### 1. Easy Mental Model: Free-Plan Guardrails at the Bank Vault

* Setting **`backup_retention_period = 7`** tells RDS: *"Automatically take a daily snapshot every night and keep 7 rolling days for Point-In-Time Recovery (PITR)."*
* Even though AWS gives a free-tier storage allowance on single DBs, newer AWS Free Plan sandboxes explicitly restrict automated snapshot retention to **`0`** (`FreeTierRestrictionError`) unless you upgrade to a Paid Plan.

#### 2. Comparing Lab (`Free Plan`) vs. Live Production RDS Settings

| Setting | AWS Free Plan (`voiceseek` Lab) | Paid Customer Production |
|---|---|---|
| **`backup_retention_period`** | **`0`** *(required by Free Plan SCP/limit)* | **`7`–`35` days** *(automated snapshots + PITR)* |
| **`multi_az`** | `false` *(Single-AZ)* | **`true`** *(synchronous standby across 2 AZs)* |
| **`deletion_protection`** | `false` *(so `terraform destroy` works cleanly)* | **`true`** *(prevents accidental DB drop)* |
| **`skip_final_snapshot`** | `true` *(fast lab teardown)* | **`false`** *(creates safety snapshot on delete)* |

#### 3. Explaining Everything We Changed in `storage-data.tf`

* Updated `aws_db_instance.postgres`:
  * `backup_retention_period = 0` *(matches AWS Free Plan)*
  * Kept `storage_encrypted = true` + `kms_key_id = aws_kms_key.main.arn` + `publicly_accessible = false` + `enabled_cloudwatch_logs_exports = ["postgresql", "upgrade"]`

#### 4. How It Is Used in Real-World Production

* **Parameterizing By Workspace (`var.environment`):** Real platform teams drive `backup_retention_period`, `multi_az`, and `deletion_protection` from `locals`/`tfvars` maps (`dev/lab = 0`, `prod = 14–35`), keeping **one** Terraform codebase across both sandbox and strict production accounts!

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — Point-In-Time Recovery (PITR) Needs `backup_retention_period >= 1`:** When `backup_retention_period = 0`, automated daily snapshots **and** 5-minute transaction-log PITR are turned off. Always set `>= 7` before storing real customer data on a Paid account!

---

## Q2: Why did we also set `performance_insights_enabled = false` on `db.t4g.micro`, and which instance classes support Performance Insights?

### Short Summary

AWS RDS **Performance Insights** is **not supported on `.micro` DB instance classes (`db.t4g.micro`, `db.t3.micro`)** — it requires **`db.t4g.small` (2 GiB RAM) or larger**. Leaving `performance_insights_enabled = true` on `db.t4g.micro` triggers a second RDS API rejection right after the backup error, so setting **`performance_insights_enabled = false`** keeps `db.t4g.micro` valid cleanly!

---

### Detailed Explanation

#### 1. Easy Mental Model: Dashboard Telemetry Needs Spare Dashboard Memory

* Performance Insights runs an in-memory query sampler inside the RDS host to visualize SQL wait events and top slow queries.
* **`db.t4g.micro`** only has **1 GiB RAM** total for Linux + PostgreSQL, so AWS blocks Performance Insights on `.micro` tiers (`db.t4g.small` with 2 GiB RAM is the minimum Graviton tier that supports it!).

#### 2. Explaining What We Configured

| Instance Class | RAM | Performance Insights Allowed? | Cost vs Benefit |
|---|---|---|---|
| **`db.t4g.micro`** *(Current Lab)* | `1 GiB` | **No** (`performance_insights_enabled = false`) | Cheapest Graviton RDS tier; ideal for dev/CI verification. |
| **`db.t4g.small`** *(Prod Baseline)* | `2 GiB` | **Yes** (`7` days standard retention = `$0.00`) | Unlocks SQL Wait-Event & Top-Queries profiler in Console! |

#### 3. How It Is Used in Real-World Production

* Production PostgreSQL teams run **`db.t4g.small` or `db.r6g.*`+**, enable Performance Insights encrypted with the team's KMS CMK (`performance_insights_kms_key_id`), and pair it with CloudWatch Logs (`postgresql`, `upgrade`) to catch N+1 queries and lock contention immediately.

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — Sequential API Validation Errors:** AWS `CreateDBInstance` checks parameters sequentially — fixing only `backup_retention_period` without checking `performance_insights_enabled` on `.micro` would waste a retry cycle hitting the Performance Insights error next!

---

## Q3: Why didn't Terraform recreate `voiceseek-prod-redis` (ElastiCache Valkey) or the `3` Secrets when RDS failed mid-apply?

### Short Summary

Terraform updates **`terraform.tfstate` incrementally in real time as each individual resource finishes**, **not** only at the very end of `terraform apply`. Because `voiceseek-prod-redis` (`6m 30s`), `/voiceseek/prod/redis-url`, and the `3` Secrets Manager secrets all completed cleanly before RDS failed, they are already saved inside `terraform.tfstate` — so the next **`terraform apply`** skips them (`0` recreations!) and builds **only the remaining `9` resources**.

---

### Detailed Explanation

#### 1. Easy Mental Model: Auto-Saving Checkpoints After Every Completed Room

* Think of `terraform apply` like a video game that hits an **auto-save checkpoint** every single second a resource turns green (`Creation complete`).
* Even if boss #8 (`voiceseek-prod-db`) fails validation, resources #1–#7 (Secrets, Subnet Groups, ElastiCache Valkey `6m 30s`, `/voiceseek/prod/redis-url`) stay permanently saved in `terraform.tfstate` — you never lose that 6.5-minute Valkey build!

#### 2. How Terraform State Locking & Incremental Persistence Work Under the Hood

1. Each parallel resource goroutine reports `Creation complete` → Terraform writes its real AWS ID into `terraform.tfstate` immediately.
2. When `aws_db_instance.postgres` throws an error, Terraform aborts downstream dependents (`aws_secretsmanager_secret_version.db`, `aws_autoscaling_group.tiers`, `aws_autoscaling_policy.cpu`, `aws_iam_role_policy.codebuild`) safely, flushes the final `terraform.tfstate`, and exits non-zero.
3. Re-running `terraform apply` refreshes state against AWS and plans **only** `9 to add, 0 to change, 0 to destroy`!

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — Never Delete `terraform.tfstate` After a Partial Failure:** If you deleted `terraform.tfstate` mid-apply, Terraform would lose track of every resource created before the error and hit `AlreadyExists` across the entire account! Always fix the `.tf` error and simply re-run `terraform apply`.
