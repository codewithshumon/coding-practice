# Step 1 — Mini-Step 1.4a: Create S3 Bucket for VPC Flow Logs (`Create bucket` Screen Deep Dive)

**AWS Console Path:** `Alt+S → S3 → Buckets → Create bucket` (`us-east-2` / Ohio)  
**Parent Runbook:** [voiceseek-ec2-complete-runbook.md](../voiceseek-ec2-complete-runbook.md) (`Step 1 — Sub-part 1.4`)  
**Purpose:** Create a secure, private Amazon S3 bucket (**`voiceseek-prod-vpc-flow-logs-043699392309`**) to store partitioned Parquet **VPC Flow Logs** from `voiceseek-prod-vpc`. In real-world production, teams send VPC Flow Logs to S3 instead of CloudWatch Logs because S3 storage is **`~22×` cheaper** (`$0.023/GB` vs `$0.50/GB` ingestion) and natively queryable by Amazon Athena.

---

## Where to Go in the AWS Console

1. **Top AWS Search Bar (`Alt+S`):** Type **`S3`** → click **S3** *(Scalable Storage in the Cloud)*.
2. In the left sidebar (or main screen), click **`Buckets`** → click the orange **`Create bucket`** button.
3. *(Verify top-right AWS Region is still **US East (Ohio) `us-east-2`**!)*

---

## Quick Reference Table (`Create bucket` Fields)

| # | Exact AWS Console Field Name | Value to Put | Cost Impact | Mutability |
| :--- | :--- | :--- | :--- | :--- |
| **1** | `AWS Region` | `US East (Ohio) us-east-2` | `$0` | **No** |
| **2** | `Bucket type` & `Bucket namespace` | `General purpose` & `Global namespace` | `$0.023/GB/mo` | **No** |
| **3** | `Bucket name` | `voiceseek-prod-vpc-flow-logs-043699392309` | `$0` | **No** |
| **4** | `Object Ownership` | `ACLs disabled (recommended)` | `$0` | Yes |
| **5** | `Block Public Access settings for this bucket` | **Checked:** `Block all public access` | `$0` | Yes |
| **6** | `Bucket Versioning` | `Disable` *(for disposable log bucket; enable on media/backups!)* | `$0` | Yes |
| **7** | `Tags` *(optional)* | `Name = voiceseek-prod-vpc-flow-logs`, `Environment = prod` | `$0` | Yes |
| **8** | `Default encryption` & `Default storage class` | `SSE-S3` (`Bucket Key: Enable`) & `Standard` | `$0` | Yes |
| **9** | `Object Lock` *(Advanced settings)* | `Disable` | `$0` | **No** (can only enable at creation or later with versioning) |

---

## Field-by-Field Deep Dive (With Production & Interview Details)

### Field 1 & 2: `AWS Region`, `Bucket type` & `Bucket namespace`
* **Exact Field Names:** `AWS Region`, `Bucket type`, `Bucket namespace`
* **Exact Values to Put:** `US East (Ohio) us-east-2`, **`General purpose`**, and **`Global namespace`**
* **Why:**
  * VPC Flow Logs **must** be delivered to an S3 bucket in the **same region (`us-east-2`)** as the VPC (or pay cross-region transfer fees).
  * `Directory` buckets (S3 Express One Zone) are only for ultra-low-latency ML/HPC workloads at ~7× higher storage cost (`$0.16/GB`)—always use **`General purpose`** for logs, recordings, and artifacts.
  * `Global namespace` creates a standard S3 bucket name (`s3://voiceseek-prod-vpc-flow-logs-043699392309`); `Account Regional namespace` isolates names strictly per AWS account + region (preventing name squatting, though standard global names with your Account ID suffix work cleanly across all AWS tools/SDKs).

---

### Field 3: `Bucket name`
* **Exact Field Name:** `Bucket name`
* **Exact Value to Put:**
  ```text
  voiceseek-prod-vpc-flow-logs-043699392309
  ```
* **Why We Put This Value:**
  * **Global Uniqueness Rule (Interview Classic):** S3 bucket names must be **globally unique across ALL AWS accounts worldwide** (every region, every company!). Adding your AWS Account ID (`043699392309`) at the end prevents name collisions and clearly identifies ownership.
  * **Immutable:** Cannot be renamed after creation.

---

### Field 4: `Object Ownership`
* **Exact Field Name:** `Object Ownership`
* **Exact Value to Put:** **`ACLs disabled (recommended)`**
* **Why:** Disables legacy S3 Access Control Lists so access is controlled cleanly and strictly by IAM & Bucket Policies (modern AWS security best practice—AWS Security Hub flags ACL-enabled buckets).

---

### Field 5: `Block Public Access settings for this bucket`
* **Exact Field Name:** `Block Public Access settings for this bucket`
* **Exact Value to Put:** **Keep `Block all public access` Checked (All 4 sub-checkboxes ON)** ✅
* **Why:** VPC Flow Logs contain internal network topology (`10.0.x.x` IPs, ports, traffic patterns). Leaving Block Public Access ON guarantees nobody can ever accidentally make this bucket public—even via a bad bucket policy.

---

### Field 6: `Bucket Versioning`
* **Exact Field Name:** `Bucket Versioning`
* **Exact Value to Put:** **`Disable`** *(for this log bucket)*
* **Why:** Flow log files are write-once, time-stamped Parquet files that never get overwritten. Versioning is essential for **media/recordings** and **Terraform state** buckets (to recover deleted/overwritten files), not append-only flow logs. *(In Step 4, we'll also add an S3 Lifecycle rule to expire old logs after 30–90 days!)*

---

### Field 7: `Tags` *(Optional — Best Practice)*
* **Exact Field Name:** `Tags`
* **Exact Values to Put:** `Name = voiceseek-prod-vpc-flow-logs`, `Environment = prod`, `Purpose = vpc-flow-logs`.

---

### Field 8: `Default encryption`
* **Exact Field Name:** `Default encryption`
* **Exact Value to Put:** **`Server-side encryption with Amazon S3 managed keys (SSE-S3)`**
* **Why `SSE-S3` Instead of `SSE-KMS` Specifically for VPC Flow Logs:**
  * **Important AWS Service Delivery Gotcha:** When AWS's `delivery.logs.amazonaws.com` service writes VPC Flow Logs to S3, using **SSE-S3** works seamlessly out of the box at **`$0`**, whereas **SSE-KMS** requires manually adding a custom KMS Key Policy grant for `delivery.logs.amazonaws.com` AND incurs per-request KMS API fees on thousands of small log files!
  * *(For sensitive media/call recordings and RDS backups in Steps 3 & 4, we DO use Customer-Managed KMS keys!)*

---

## Verification & Immediate Next Step

1. Fill in Fields `1`–`8` and click **`Create bucket`**.
2. Verify `voiceseek-prod-vpc-flow-logs-043699392309` appears in your S3 Buckets list in `us-east-2`.
3. **Next Mini-Step (1.4b):** We will go back to **VPC → `voiceseek-prod-vpc` → Flow logs → Create flow log** and attach `voiceseek-prod-vpc` to this S3 bucket in **Parquet + Hourly Partitioned** format!
