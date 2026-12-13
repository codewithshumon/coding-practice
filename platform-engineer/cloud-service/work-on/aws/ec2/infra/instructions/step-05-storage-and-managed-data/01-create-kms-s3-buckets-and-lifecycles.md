# Step 5 — Mini-Step 5.1: Create 2 KMS S3 Buckets & Lifecycles (`storage-data.tf`)

**Folder:** `instructions/step-05-storage-and-managed-data/`  
**Target File:** [`../../storage-data.tf`](../../storage-data.tf) (`L1-L108`)  
**Cost:** `$0.023/GB/mo` stored data (`$0.00` empty)  
**Previous:** [`../step-04-iam-kms-and-secrets/03-create-secrets-containers-and-ssm-params.md`](../step-04-iam-kms-and-secrets/03-create-secrets-containers-and-ssm-params.md)  
**Next:** [`02-create-rds-postgres-and-db-secret.md`](./02-create-rds-postgres-and-db-secret.md)

---

## 1. What You Need to Do

Using `local.kms_buckets` (`media`, `deploy_artifacts`):
1. Provision `aws_s3_bucket.kms`, `public_access_block` (all 4 `true`), `versioning` (`Enabled`), and `SSE-KMS` with **`bucket_key_enabled = true`**.
2. Add `aws_s3_bucket_lifecycle_configuration.kms` (`depends_on = [aws_s3_bucket_versioning.kms]`) expiring noncurrent versions after 30 days (retaining `5` versions on `deploy_artifacts`), aborting incomplete multipart uploads at 7 days, and cleaning delete markers.
3. Enable `aws_s3_bucket_logging.media` targeting `aws_s3_bucket.vpc_flow_logs.id` (`s3-access-logs/media/`).

---

## 2. Why We Are Doing It

* **`bucket_key_enabled = true`:** Cuts KMS encryption request charges by ~99%.
* **Never Expire Current Objects on `deploy_artifacts`:** Only supersede **noncurrent** versions so an ASG scale-out weeks later never hits `404 NoSuchKey`.
* **`depends_on = [aws_s3_bucket_versioning.kms]`:** Prevents S3 lifecycle creation racing ahead of Bucket Versioning.

---

## 3. What Will Happen After Doing It

* Both application buckets are CMK-encrypted, private, versioned, lifecycle-capped, and audit-logged without recursive log loops.
