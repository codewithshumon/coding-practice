# Mini-Step 4.1d: Create Deploy Artifacts S3 Bucket (`voiceseek-prod-deploy-artifacts-043699392309`)

**Step:** Step 4 — Managed Production Data Tier (`step-04-managed-data-tier`)  
**Mini-Step:** `4.1d`  
**Previous:** [03-media-s3-access-logging.md](./03-media-s3-access-logging.md) (`voiceseek-prod-media-043699392309` Server Access Logging Enabled)  
**Next:** `05-deploy-artifacts-s3-lifecycle.md` (30-Day Expiration Lifecycle Rule on Deploy Artifacts Bucket)

---

## Where to Go in the AWS Console

* Click **`Buckets`** in the top breadcrumb (`Amazon S3 / Buckets / ...`) → click the orange **`Create bucket`** button.
* **Region Check:** Confirm **`US East (Ohio) us-east-2`** is selected under **AWS Region**!

---

## Quick Reference Table (`S3 → Create bucket`)

| # | Exact Console Field Name | Value to Put | Cost Impact | Mutability |
|---|---|---|---|---|
| 1 | **AWS Region** | **`US East (Ohio) us-east-2`** | `$0.00` idle | **Immutable** |
| 2 | **Bucket type** | **`General purpose`** | `$0.023/GB/mo` when bundles stored | **Immutable** |
| 3 | **Bucket name** | `voiceseek-prod-deploy-artifacts-043699392309` *(must match Step 3 IAM policies verbatim!)* | Free | **Immutable** |
| 4 | **Object Ownership** | **`ACLs disabled (recommended)`** | Free | Mutable anytime |
| 5 | **Block Public Access** | Keep **`Block all public access`** **CHECKED** (all 4 boxes ON) | Free | Mutable anytime |
| 6 | **Bucket Versioning** | **`Enable`** *(required for rollback of CodeDeploy revisions!)* | Free idle | Mutable (Suspend) |
| 7 | **Tags** | `Name = voiceseek-prod-deploy-artifacts-043699392309`, `Environment = prod`, `Project = voiceseek`, `Tier = cicd` | Free | Mutable anytime |
| 8 | **Default encryption → Encryption type** | **`Server-side encryption with AWS Key Management Service keys (SSE-KMS)`** | Uses your CMK | Mutable anytime |
| 9 | **Default encryption → AWS KMS key** | **`Choose from your AWS KMS keys`** → **`voiceseek-prod-kms`** (`2c0f4c51-bd14-4da7-8aa7-e2cd8542cbb9`) | Included | Mutable anytime |
| 10 | **Default encryption → Bucket Key** | **`Enable`** | Saves up to 99% KMS fees | Mutable anytime |
| 11 | **Advanced settings → Object Lock** | Keep **`Disable`** | Free | **Immutable** |

---

## Field-by-Field Deep Dive

### 1. Why a Dedicated Deploy Artifacts Bucket (`voiceseek-prod-deploy-artifacts-043699392309`)?
* In Step 3 (`02`–`04`), you scoped each EC2 tier's IAM role to read **only its own prefix** inside this exact bucket:
  * `voiceseek-frontend-ec2-role` → `s3://voiceseek-prod-deploy-artifacts-043699392309/frontend/*`
  * `voiceseek-backend-ec2-role` → `s3://voiceseek-prod-deploy-artifacts-043699392309/backend/*`
  * `voiceseek-dialer-ec2-role` → `s3://voiceseek-prod-deploy-artifacts-043699392309/dialer/*`
* **Why `Bucket Versioning = Enable`?** Allows **instant rollback** in CodeDeploy / GitHub Actions by deploying a previous object `VersionId` if a bad release goes out!
* **Why `SSE-KMS` (`voiceseek-prod-kms`) + `Bucket Key = Enable`?** Remember your EC2 roles have `kms:ViaService = s3.us-east-2.amazonaws.com` specifically so EC2 instances can decrypt KMS-encrypted release bundles during `CodeDeploy` or `ASG Instance Refresh`!

---

## Verification & Immediate Next Step

1. Verify **AWS Region = `us-east-2`**, **Bucket name = `voiceseek-prod-deploy-artifacts-043699392309`**, **Versioning = Enable**, **SSE-KMS = `voiceseek-prod-kms`**, **Bucket Key = Enable**, and all 4 **Tags**.
2. Click **`Create bucket`**.
3. Send a screenshot of **`voiceseek-prod-deploy-artifacts-043699392309`** created — next (`4.1e`) we add its 30-day build expiration Lifecycle rule, and then create your free **RDS & ElastiCache Subnet Groups**!
