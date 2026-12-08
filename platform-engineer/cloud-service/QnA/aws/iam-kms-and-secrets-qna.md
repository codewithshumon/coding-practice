# AWS IAM, KMS Encryption, IMDSv2 & Secrets Manager Q&A

**Provider:** AWS (`us-east-2` / Ohio)  
**Topic:** AWS Key Management Service (KMS), Envelope Encryption, Key Material & Automatic Rotation, IAM Least-Privilege, and Production Security

---

## Q1: What is AWS KMS, how does it work, explain everything we configured to create `alias/voiceseek-prod-kms` (including Key Material & Rotations), how can I easily understand it, and how is it used in real-world production?

### Short Summary

**AWS KMS (Key Management Service)** is AWS's centralized cryptographic vault backed by **FIPS 140-3 Hardware Security Modules (HSMs)**. Your Customer-Managed Key (**CMK**, `alias/voiceseek-prod-kms`, `keyId: 2c0f4c51-bd14-4da7-8aa7-e2cd8542cbb9`) **never leaves AWS KMS hardware in plaintext**.

Instead of encrypting gigabytes of RDS databases, EBS disks, S3 recordings, and Secrets Manager passwords directly inside KMS (which would be slow), KMS uses **Envelope Encryption**: KMS generates a fast local **Data Encryption Key (DEK)** for each disk/file/secret, encrypts the DEK with your **CMK**, and stores the encrypted DEK right next to the encrypted data. Every decrypt operation checks IAM + KMS Key Policy and gets logged in CloudTrail.

---

### Detailed Explanation

#### 1. Easy Mental Model: The Bank Safe Deposit Master Key (Envelope Encryption)

Imagine VoiceSeek has **1,000 locked safes** (your EBS root disks, RDS PostgreSQL storage, Redis cache, S3 call recordings, and Secrets Manager passwords):

* Each safe has its own **Silver Key (Data Encryption Key / DEK)** used locally to lock and unlock the safe at lightning speed.
* Now, where do you store all 1,000 Silver Keys safely? You put each Silver Key inside a locked envelope and seal it with **ONE Master Gold Key (`voiceseek-prod-kms`)** that **never leaves the AWS HSM vault**!
* **When an EC2 server or RDS wants to read data:**
  1. RDS/S3 takes the sealed envelope (encrypted Data Key) and asks AWS KMS: *"Please unlock this envelope using `voiceseek-prod-kms`."*
  2. KMS checks two locks: **Does your IAM role (`voiceseek-backend-ec2-role`) have `kms:Decrypt`?** AND **Does the KMS Key Policy allow it?**
  3. If yes, KMS unseals the envelope inside hardware and hands back the plaintext Silver Key (`DEK`) in RAM so RDS/S3 can decrypt the data — and logs `"Backend role decrypted key at 00:54"` in **AWS CloudTrail**!

**How does `Key material and rotations` work easily?**
* Inside your KMS Key (`voiceseek-prod-kms`), the **Key ID / ARN (`2c0f4c51-...`) is the permanent lock label**, while the **Key Material (`f9b44841...`)** is the hidden cryptographic 256-bit secret teeth inside it.
* Every **365 days**, AWS KMS automatically creates a **new Key Material version** and marks it **`Current`** (`Next rotation date: Dec 09, 2027`).
* **Magic part:** AWS **keeps all previous key material versions** safely inside KMS forever! New data/secrets use the **new** key material, while old EBS snapshots or RDS backups encrypted last year still decrypt seamlessly because KMS knows which historical key material sealed that envelope — **zero downtime, zero re-encryption of terabytes of data!**

---

#### 2. Explaining Every Single Setting We Configured (`alias/voiceseek-prod-kms`)

| Setting We Chose | Exact Value | Why We Chose It |
|---|---|---|
| **Key Type** | **`Symmetric`** (`SYMMETRIC_DEFAULT` — AES-256-GCM) | AWS services (**EBS, RDS, ElastiCache, S3, Secrets Manager, CloudWatch Logs**) only support Symmetric AES-256 keys for envelope encryption. |
| **Key Usage** | **`Encrypt and decrypt`** | Required for encrypting/decrypting disks, databases, objects, and secrets (`Generate and verify MAC` is only for HMAC signing). |
| **Key Material Origin** | **`AWS KMS` (`KMS - recommended`)** | AWS generates and protects the 256-bit key inside multi-tenant FIPS 140-3 HSMs automatically (`External`/BYOK or `CloudHSM` are only for strict financial/gov key-custody mandates). |
| **Regionality** | **`Single-Region key`** (`us-east-2`) | All VoiceSeek infrastructure runs in Ohio (`us-east-2`). *(Multi-Region keys `mrk-...` are used for cross-region active-active DR so `us-west-2` can decrypt backups encrypted in `us-east-2`.)* |
| **Alias** | **`voiceseek-prod-kms`** (`alias/voiceseek-prod-kms`) | Gives a human-friendly name to UUID `2c0f4c51-bd14-4da7-8aa7-e2cd8542cbb9` so Terraform, CLI, and humans don't hardcode raw UUIDs. |
| **Key Policy (`Step 5`)** | **`Enable IAM User Permissions`** (`arn:aws:iam::043699392309:root → kms:*`) | **Crucial!** In KMS, IAM policies *alone* do nothing unless the Key Policy trusts `account:root`. Keeping this statement delegates access control to your least-privilege IAM policies (like `kms:ViaService` on `voiceseek-frontend-ec2-role` and `voiceseek-backend-ec2-role`) and prevents locking out your Root/Admin account. |
| **Key Deletion (`Step 3`)** | **`Allow key administrators to delete this key`** *(checked)* | Ensures you can schedule key deletion (`7-day` minimum waiting period) during cleanup/teardown. |
| **Automatic Key Rotation** | **`Enabled` (`365 days`, next `Dec 09, 2027`)** | Rotates the backing **Key Material** yearly with zero downtime; satisfies SOC 2, PCI-DSS, HIPAA, and CIS AWS Benchmark compliance checks. |

---

#### 3. Why We Created Our Own CMK (`$1/mo`) Instead of AWS-Managed Keys (`aws/ebs`, `aws/rds`, `aws/s3`)

AWS gives free **AWS-managed keys** (`aws/ebs`, `aws/rds`, `aws/s3`), so why do real-world production teams pay **`$1.00/month`** (`~$0.0014/hr`) for their own **Customer-Managed Key (CMK)**?

1. **Tier-by-Tier Least Privilege (Zero-Trust Secrets):**
   * With `aws/secretsmanager`, any role allowed to read *any* secret often gets broad access to decrypt. With our CMK + **`kms:ViaService`**, we ensured **`voiceseek-frontend-ec2-role` CANNOT decrypt secrets via `secretsmanager.us-east-2.amazonaws.com`** at all!
2. **Sharing Encrypted AMIs & Snapshots Across Accounts:**
   * AWS **forbids** sharing EBS snapshots or Golden AMIs encrypted with the default `aws/ebs` key. A CMK (`voiceseek-prod-kms`) lets CI/CD build accounts share Golden AMIs with Prod/Staging accounts cleanly.
3. **One Central Audit Trail & Instant Kill-Switch:**
   * All VoiceSeek data across **6 services** (EBS, RDS, Redis, S3, Secrets Manager, CloudWatch Logs) traces back to one auditable key in CloudTrail. Disabling the key freezes decryption across the entire stack instantly in a major breach.

---

#### 4. How AWS KMS Is Used in Real-World Production

1. **Multi-Account Golden AMI Pipelines (CI/CD → Staging → Prod):**
   * Packer builds an encrypted Golden AMI in a shared `Security/Build` AWS account using a CMK, then grants `kms:CreateGrant` / `kms:Decrypt` in the KMS Key Policy to Prod and Staging accounts so ASGs can boot from it.
2. **Compliance Audits (SOC 2 Type II / HIPAA / ISO 27001 / PCI-DSS):**
   * Auditors check: *"Are all EBS volumes, RDS instances, S3 buckets, and Log Groups encrypted with a CMK, and is automatic 365-day key rotation enabled?"* — AWS Config rule `cmk-backing-key-rotation-enabled` passes because you enabled rotation!
3. **Service Principal Key Policy Rules (e.g. CloudWatch Logs):**
   * Certain AWS services (like `logs.us-east-2.amazonaws.com` for CloudWatch Log Groups or `cloudtrail.amazonaws.com`) don't use your EC2 IAM role to encrypt logs — the **AWS service itself** calls KMS, so production teams add a `Service` principal block in the KMS **Key Policy** before attaching the CMK to CloudWatch Log Groups (we will do this in Step 9!).
4. **Envelope Encryption Inside Apps (`kms:GenerateDataKey`):**
   * High-security SaaS apps encrypt sensitive customer PII (e.g., call transcripts or API tokens inside PostgreSQL rows) using envelope encryption (`GenerateDataKey` in app code) so even someone with raw SQL read access can't read encrypted columns without KMS permissions.

---

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — You CANNOT Delete a KMS Key Immediately:**
  * To prevent accidental permanent destruction of encrypted backups, AWS enforces a **7 to 30 day pending deletion window** (minimum `7 days`). Billing (`$1/mo`) **stops immediately** once scheduled for deletion!
* **Gotcha 2 — Both Key Policy AND IAM Policy Must Agree:**
  * Unlike S3 or EC2 where an IAM policy alone grants access inside the same account, **KMS ignores IAM policies unless the KMS Key Policy explicitly trusts `:root`** (`"Enable IAM User Permissions"`).
* **Gotcha 3 — `4 KB` Direct Encrypt Limit:**
  * Direct `kms:Encrypt` API calls have a **4 KB payload limit**! Anything bigger (files, disks, DB blocks) must use `kms:GenerateDataKey` (Envelope Encryption).
* **Gotcha 4 — On-Demand Rotation & `25` Limit:**
  * AWS allows custom rotation periods (`90–2560 days`, default `365 days`) and up to **25 on-demand manual rotations** per key (useful immediately after an employee leaves or a suspected incident).
