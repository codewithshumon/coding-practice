# Mini-Step 3.1: Create Customer-Managed KMS Key (`alias/voiceseek-prod-kms`)

**Step:** Step 3 — IAM Roles, KMS Encryption, IMDSv2 & Secrets Manager (`step-03-iam-kms-secrets`)  
**Mini-Step:** `3.1`  
**Previous:** [../step-02-security-groups-waf/14-add-waf-rate-limit-and-create.md](../step-02-security-groups-waf/14-add-waf-rate-limit-and-create.md) (`voiceseek-prod-waf` created — Step 2 COMPLETED!)  
**Next:** `02-create-frontend-iam-role.md` (Sub-part `3.2a` — `voiceseek-frontend-ec2-role`)

---

## Where to Go in the AWS Console

* **Keyboard Shortcut (`Alt+S`):** Press `Alt+S` (`Option+S` on macOS) → type `KMS` → click **Key Management Service (KMS)**.
* **Left Sidebar:** Click **`Customer managed keys`** *(do NOT confuse with `AWS managed keys`!)*.
* **Region Check:** Confirm **`Ohio (us-east-2)`** is selected in the top-right header.
* Click the orange **`Create key`** button.

---

## Quick Reference Table (`KMS → Create key` Wizard)

| Wizard Step | Exact Console Field Name | Value to Put | Cost Impact | Mutability |
|---|---|---|---|---|
| **Step 1: Configure key** | **Key type** | **`Symmetric`** | `$1.00/mo` (`~$0.0014/hr` prorated) | **Immutable** |
| **Step 1: Configure key** | **Key usage** | **`Encrypt and decrypt`** | Included | **Immutable** |
| **Step 1: Advanced options** | **Key material origin** | **`KMS - recommended`** | Included | **Immutable** |
| **Step 1: Advanced options** | **Regionality** | **`Single-Region key`** | Included | **Immutable** |
| **Step 2: Add labels** | **Alias** | `voiceseek-prod-kms` *(shows as `alias/voiceseek-prod-kms`)* | Free | Mutable (aliases can be updated/added) |
| **Step 2: Add labels** | **Description - optional** | `Customer-managed KMS key for VoiceSeek EBS, RDS, ElastiCache, S3, Secrets Manager, and CloudWatch Logs` | Free | Mutable anytime |
| **Step 2: Add labels** | **Tags - optional** | `Name = voiceseek-prod-kms`, `Environment = prod`, `Project = voiceseek` | Free | Mutable anytime |
| **Step 3: Key administrators** | **Key administrators** | Select your current admin user/role (e.g., `Work Shumon` / admin IAM role) | Free | Mutable anytime |
| **Step 3: Key administrators** | **Key deletion** | Keep **`Allow key administrators to delete this key`** checked | Free | Mutable anytime |
| **Step 4: Key usage permissions** | **This account / Other AWS accounts** | Leave unchecked/empty for now *(default root trust lets IAM roles use it)* | Free | Mutable anytime |
| **Post-Create (`Key rotation` tab)** | **Automatic key rotation** | **Enable (`Every 1 year` / `365 days`)** | `$0` first 2 rotations/yr (negligible) | Mutable anytime |

> [!NOTE]
> **KMS Cost & Deletion Rules (Read Before Creating):**
> * **Cost:** **`$1.00/month`** per Customer-Managed Key (`~$0.0014/hour`) + `$0.03` per `10,000` API calls.
> * **Mandatory Deletion Waiting Period:** AWS never deletes a KMS key instantly (to prevent irreversible data loss). During teardown, you schedule deletion with a **7–30 day waiting period** (`7 days` minimum); billing stops immediately once scheduled for deletion!

---

## Field-by-Field Deep Dive

### 1. Key type (`Symmetric` vs. `Asymmetric`) & Key usage
* **Exact Values:** **`Symmetric`** | **`Encrypt and decrypt`**
* **Why We Put Those Values:**
  * AWS services (EBS, RDS, ElastiCache, S3, Secrets Manager, CloudWatch Logs) **only** support **`Symmetric`** AES-256-GCM keys for envelope encryption (`aws:kms`).
  * `Asymmetric` keys (RSA/ECC) are for external public-key cryptography or JWT signing (`SIGN_VERIFY`), not disk/database encryption.
* **Gotchas / Interview Notes:** **Immutable!** You cannot change key type or usage after creation.

### 2. Advanced options: Key material origin & Regionality
* **Key material origin (`KMS - recommended`):** Lets AWS generate and securely manage the 256-bit HSM backing key inside FIPS 140-3 HSMs (`External` / `AWS CloudHSM` are only for strict BYOK financial/government mandates).
* **Regionality (`Single-Region key` vs. `Multi-Region key`):**
  * Single-Region (`us-east-2`) is standard when all primary infrastructure lives in one region (`Ohio`).
  * **Interview Note:** Why would an enterprise pick **Multi-Region key (`mrk-...`)**? When doing **cross-region RDS Read Replicas**, **S3 Cross-Region Replication (CRR)** with SSE-KMS, or **Global DynamoDB Tables** so encrypted snapshots/secrets replicated to `us-west-2` can be decrypted without re-encrypting every byte during failover!

### 3. Alias (`voiceseek-prod-kms`)
* **Exact Value:** `voiceseek-prod-kms`
* **Why We Put That Value:** Every AWS KMS key gets a random UUID (`arn:aws:kms:us-east-2:043699392309:key/xxxxxxxx-...`). Referencing `alias/voiceseek-prod-kms` in CLI/Terraform/IAM makes configurations human-readable and lets you swap keys cleanly later.

### 4. Key Administrators & Key Usage Permissions
* **Key Administrators:** Grants your admin identity permission to update the Key Policy, rotate keys, or schedule key deletion—without locking yourself out of the key (`Lockout Prevention`).
* **Key Usage Permissions:**
  * The default Key Policy includes a statement trusting `arn:aws:iam::043699392309:root`, which **delegates** usage control to **IAM Policies** on your EC2 roles (`voiceseek-backend-ec2-role`, `voiceseek-dialer-ec2-role` created in `3.2`).
  * **Why CMK instead of AWS-Managed Key (`aws/ebs`, `aws/rds`, `aws/s3`)?**
    1. **Cross-account / Golden AMI Sharing:** You cannot easily share EBS snapshots or Golden AMIs encrypted with the default `aws/ebs` key; a CMK lets you control access explicitly!
    2. **Instant Kill-Switch / Auditability:** With a CMK, every `kms:Decrypt` call is logged in CloudTrail, and you can grant/revoke `kms:Decrypt` on specific Secrets Manager secrets per EC2 tier (`Frontend` gets **zero** decrypt access to `voiceseek/prod/db`!).

### 5. Post-Creation Step: Enable Automatic Yearly Key Rotation
* **Setting:** Open `alias/voiceseek-prod-kms` → **`Key rotation`** tab → **`Edit`** → check **`Automatically rotate this KMS key every year`** (`Rotation period: 365 days`).
* **Why:** Required by **SOC 2, PCI-DSS, HIPAA, and CIS AWS Foundations Benchmark**. AWS rotates the backing cryptographic material seamlessly without changing the Key ID/ARN or breaking decryption of older EBS snapshots/RDS backups (AWS retains old key versions transparently for decryption).

---

## Verification & Immediate Next Step

1. Walk through **Steps 1 → 5** of the `Create key` wizard and click **`Finish`**.
2. Click **`voiceseek-prod-kms`** in **Customer managed keys**, open the **`Key rotation`** tab, click **`Edit`**, and enable **`Automatically rotate this KMS key every year` (`365 days`)** → **`Save`**.
3. Copy/save your new **Key ID / ARN** and send a screenshot of the created **`voiceseek-prod-kms`** page to proceed to **Mini-Step `3.2a`: Create Least-Privilege IAM Role for Frontend EC2 (`voiceseek-frontend-ec2-role`)**!
