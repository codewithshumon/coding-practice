# Step 2 — Mini-Step 2.4: Enable Parquet Hourly VPC Flow Logs (`vpc.tf`)

**Folder:** `instructions/step-02-vpc-and-endpoints/`  
**Target File:** [`../../vpc.tf`](../../vpc.tf) (`L209-L273`)  
**Cost:** S3 storage only (`$0.023/GB/mo`, 30-day automatic deletion)  
**Previous:** [`03-create-s3-and-privatelink-endpoints.md`](./03-create-s3-and-privatelink-endpoints.md)  
**Next:** [`../step-03-security-waf-and-cli-check/01-create-eight-chained-security-groups.md`](../step-03-security-waf-and-cli-check/01-create-eight-chained-security-groups.md)

---

## 1. What You Need to Do

Add Flow Logs storage + subscription in `vpc.tf`:
1. `aws_s3_bucket.vpc_flow_logs` + `public_access_block` (all 4 `true`) + `AES256` (`SSE-S3`) encryption + `30`-day expiration lifecycle rule (`filter {}`).
2. `aws_flow_log.vpc` (`traffic_type = "ALL"`, `max_aggregation_interval = 60`, `destination_options { file_format = "parquet", per_hour_partition = true }`, `depends_on = [aws_s3_bucket_public_access_block.vpc_flow_logs]`).

---

## 2. Why We Are Doing It

* **`AES256` (SSE-S3) Over SSE-KMS:** High-frequency VPC Flow Log delivery writes thousands of small files; SSE-S3 avoids KMS per-request charges and avoids needing custom `delivery.logs.amazonaws.com` KMS grants.
* **`ALL` + `parquet` + `per_hour_partition = true`:** Logs both `ACCEPT` and `REJECT` packets (essential for diagnosing SG/NACL drops!) in compressed columnar Parquet for cheap, fast Athena queries, with 30-day expiry capping storage cost.

---

## 3. What Will Happen After Doing It

* Every packet crossing VPC ENIs is captured in hourly Parquet partitions inside `voiceseek-prod-vpc-flow-logs-<account_id>` and purged automatically after 30 days.
