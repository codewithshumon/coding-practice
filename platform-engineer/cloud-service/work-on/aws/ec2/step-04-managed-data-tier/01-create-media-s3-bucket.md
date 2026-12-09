# Mini-Step 4.1a: Create Hardened Media S3 Bucket (`voiceseek-prod-media-043699392309`)

**Step:** Step 4 — Managed Production Data Tier (RDS, RDS Proxy, ElastiCache & S3) (`step-04-managed-data-tier`)  
**Mini-Step:** `4.1a`  
**Previous:** [../step-03-iam-kms-secrets/07-create-ssm-parameters.md](../step-03-iam-kms-secrets/07-create-ssm-parameters.md) (Step 3 COMPLETED!)  
**Next:** `02-harden-media-s3-lifecycle-logging.md` (Lifecycle Intelligent-Tiering/Glacier + S3 Server Access Logging)

---

## Where to Go in the AWS Console

* **Keyboard Shortcut (`Alt+S`):** Press `Alt+S` (`Option+S` on macOS) → type `S3` → click **S3**.
* **Left Sidebar:** Click **`General purpose buckets`**, then click the orange **`Create bucket`** button.
* **Region Check:** Confirm **`US East (Ohio) us-east-2`** is selected under **AWS Region** on the Create bucket form! *(Remember: S3 console header says `Global`, so you MUST pick `us-east-2` inside the form!)*

---

## Quick Reference Table (`S3 → Create bucket`)

| # | Exact Console Field Name | Value to Put | Cost Impact | Mutability |
|---|---|---|---|---|
| 1 | **AWS Region** | **`US East (Ohio) us-east-2`** | Free (empty bucket = `$0.00`) | **Immutable** |
| 2 | **Bucket type** | **`General purpose`** | `$0.023/GB/mo` when storing files | **Immutable** |
| 3 | **Bucket name** | `voiceseek-prod-media-043699392309` *(must match your IAM policies verbatim!)* | Free | **Immutable** |
| 4 | **Object Ownership** | **`ACLs disabled (recommended)`** | Free | Mutable anytime |
| 5 | **Block Public Access settings** | Keep **`Block all public access`** **CHECKED** (all 4 boxes ON) | Free | Mutable anytime |
| 6 | **Bucket Versioning** | **`Enable`** | Only stores versions if overwritten/deleted | Mutable (can Suspend, never back to Disabled) |
| 7 | **Tags** | `Name = voiceseek-prod-media-043699392309`, `Environment = prod`, `Project = voiceseek`, `Tier = data` | Free | Mutable anytime |
| 8 | **Default encryption → Encryption type** | **`Server-side encryption with AWS Key Management Service keys (SSE-KMS)`** | Uses your CMK | Mutable anytime |
| 9 | **Default encryption → AWS KMS key** | **`Choose from your AWS KMS keys`** → **`voiceseek-prod-kms`** (`2c0f4c51-bd14-4da7-8aa7-e2cd8542cbb9`) | `$0.03` / 10k calls | Mutable anytime |
| 10 | **Default encryption → Bucket Key** | **`Enable`** *(cuts KMS API fees by up to 99%!)* | **Saves money!** | Mutable anytime |
| 11 | **Advanced settings → Object Lock** | Keep **`Disable`** *(unless immutable WORM compliance is required)* | Free | **Immutable** if Enabled |

---

## Field-by-Field Deep Dive

### 1. Bucket Name (`voiceseek-prod-media-043699392309`)
* **Why Exact Spelling Matters:** Your `voiceseek-backend-ec2-role` (`s3:Get/Put/DeleteObject`) and `voiceseek-dialer-ec2-role` (`s3:Get/PutObject`) inline policies from Step 3 already hardcode `arn:aws:s3:::voiceseek-prod-media-043699392309/*`. Any typo would cause `403 AccessDenied` on call recording uploads!

### 2. Block All Public Access + Pre-Signed URLs (Real-World Pattern)
* VoiceSeek stores private customer **call recordings** and **lead CSV exports** here. Never make the bucket public. Instead, Backend EC2 uses its IAM role (`voiceseek-backend-ec2-role`) to generate **short-lived S3 Pre-Signed URLs (e.g., 5-minute expiry)** when an authenticated user clicks "Play recording" in Next.js!

### 3. `SSE-KMS` (`voiceseek-prod-kms`) + `S3 Bucket Key = Enable`
* **Why `SSE-KMS` instead of `SSE-S3`?** Meets enterprise security/compliance requirements (CMK audit trail in CloudTrail + IAM-scoped decryption).
* **Why `Bucket Key = Enable` (CRITICAL FinOps Setting!):**
  * Without Bucket Key, S3 calls KMS (`$0.03 / 10,000` requests) for **every single object upload & playback**. At 10M call recordings/month, that adds `$30+/mo` just in KMS API charges!
  * Enabling **S3 Bucket Key** caches a time-limited bucket-level data key inside S3, cutting KMS request costs by **up to 99%** with zero loss of security.

### 4. Bucket Versioning = `Enable`
* Protects call recordings and customer CSVs against accidental overwrites or `DeleteObject` bugs (`DeleteObject` only inserts a Delete Marker, allowing instant rollback). In Mini-Step `4.1b`, we will attach a Lifecycle rule to expire noncurrent versions and transition older recordings to Intelligent-Tiering / Glacier!

---

## Verification & Immediate Next Step

1. Verify **AWS Region = `us-east-2`**, **Bucket name = `voiceseek-prod-media-043699392309`**, **Block all public access = ON**, **Bucket Versioning = Enable**, **SSE-KMS = `voiceseek-prod-kms`**, and **Bucket Key = Enable**.
2. Click **`Create bucket`**.
3. Send a screenshot of the created bucket in S3 — next (`4.1b`) we add its **Lifecycle Rule** & **Server Access Logging**, then create `voiceseek-prod-deploy-artifacts-043699392309`!
