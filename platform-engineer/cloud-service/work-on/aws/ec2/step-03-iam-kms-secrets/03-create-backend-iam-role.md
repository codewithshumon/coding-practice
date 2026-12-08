# Mini-Step 3.2b: Create Least-Privilege Backend EC2 IAM Role (`voiceseek-backend-ec2-role`)

**Step:** Step 3 — IAM Roles, KMS Encryption, IMDSv2 & Secrets Manager (`step-03-iam-kms-secrets`)  
**Mini-Step:** `3.2b`  
**Previous:** [02-create-frontend-iam-role.md](./02-create-frontend-iam-role.md) (`voiceseek-frontend-ec2-role` — `Permissions policies (3)`)  
**Next:** `04-create-dialer-iam-role.md` (`voiceseek-dialer-ec2-role`)

---

## Where to Go in the AWS Console

* **From your current screen (`voiceseek-frontend-ec2-role`):** Click **`Roles`** in the top breadcrumb (`IAM / Roles / voiceseek-frontend-ec2-role`) or in the left sidebar, then click the orange **`Create role`** button.
* **Keyboard Shortcut (`Alt+S`):** Press `Alt+S` → type `IAM` → **Roles** → **`Create role`**.

---

## Quick Reference Table (`IAM → Create role` + Scoped Inline Policy)

| Phase / Screen | Exact Console Field Name | Value to Put | Cost Impact | Mutability |
|---|---|---|---|---|
| **Step 1: Trusted entity** | **Trusted entity type** | **`AWS service`** | Free | Editable anytime |
| **Step 1: Trusted entity** | **Service or use case** | **`EC2`** → **`EC2`** | Free | Editable anytime |
| **Step 2: Add permissions** | **Managed Policy 1** | Check **`AmazonSSMManagedInstanceCore`** | Free | Detach/attach anytime |
| **Step 2: Add permissions** | **Managed Policy 2** | Check **`CloudWatchAgentServerPolicy`** | Free | Detach/attach anytime |
| **Step 3: Name & create** | **Role name** | `voiceseek-backend-ec2-role` | Free | **Immutable** |
| **Step 3: Name & create** | **Description** | `Least-privilege EC2 Instance Profile for VoiceSeek NestJS Backend (SSM + CloudWatch + Deploy Artifacts + Media S3 + voiceseek/prod/* Secrets)` | Free | Mutable anytime |
| **Step 3: Name & create** | **Tags** | `Name = voiceseek-backend-ec2-role`, `Environment = prod`, `Project = voiceseek`, `Tier = backend` | Free | Mutable anytime |
| **Post-Create (`Permissions` tab)** | **Add permissions → Create inline policy (JSON)** | Policy name: `voiceseek-backend-secrets-deploy-kms-policy` (read deploy artifacts `backend/*`, read/write `voiceseek-prod-media-*`, read `voiceseek/prod/*` Secrets + SSM params, KMS via Secrets Manager/S3/EC2) | Free | Mutable anytime |

---

## Field-by-Field Deep Dive

### 1. How Backend Differs From Frontend (Least-Privilege Separation)
* **Frontend Role (`voiceseek-frontend-ec2-role`):** ZERO Secrets Manager access, ZERO media bucket write access.
* **Backend Role (`voiceseek-backend-ec2-role`):**
  1. Reads **`voiceseek/prod/*` Secrets** (`db`, `jwt`, `telephony` webhooks/Stripe/OpenAI) via Secrets Manager VPC Interface Endpoint (`vpce-0794b9fa923f859a9`).
  2. Reads non-secret config from **SSM Parameter Store** (`/voiceseek/prod/*`) via SSM VPC Endpoint (`vpce-09174d0dab65eeea7`).
  3. Reads/writes application assets (call recordings, CSV lead imports, TTS audio) in **`voiceseek-prod-media-043699392309`** via your `$0.00` **S3 Gateway Endpoint (`vpce-09ce3dd6453d13f73`)**.
  4. Reads only the **`backend/*`** prefix inside **`voiceseek-prod-deploy-artifacts-043699392309`** (never `frontend/*` or `dialer/*`!).
  5. Uses your CMK (`2c0f4c51-bd14-4da7-8aa7-e2cd8542cbb9`) **only** through `secretsmanager`, `s3`, and `ec2` (`kms:ViaService`).

### 2. Scoped Inline Policy JSON (`voiceseek-backend-secrets-deploy-kms-policy`)
```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "ReadBackendDeployArtifacts",
      "Effect": "Allow",
      "Action": [
        "s3:GetObject",
        "s3:GetObjectVersion"
      ],
      "Resource": "arn:aws:s3:::voiceseek-prod-deploy-artifacts-043699392309/backend/*"
    },
    {
      "Sid": "ListBackendArtifactsPrefix",
      "Effect": "Allow",
      "Action": "s3:ListBucket",
      "Resource": "arn:aws:s3:::voiceseek-prod-deploy-artifacts-043699392309",
      "Condition": {
        "StringLike": {
          "s3:prefix": ["backend/*"]
        }
      }
    },
    {
      "Sid": "AccessVoiceSeekMediaObjects",
      "Effect": "Allow",
      "Action": [
        "s3:GetObject",
        "s3:PutObject",
        "s3:DeleteObject"
      ],
      "Resource": "arn:aws:s3:::voiceseek-prod-media-043699392309/*"
    },
    {
      "Sid": "ListVoiceSeekMediaBucket",
      "Effect": "Allow",
      "Action": "s3:ListBucket",
      "Resource": "arn:aws:s3:::voiceseek-prod-media-043699392309"
    },
    {
      "Sid": "ReadBackendSecrets",
      "Effect": "Allow",
      "Action": [
        "secretsmanager:GetSecretValue",
        "secretsmanager:DescribeSecret"
      ],
      "Resource": "arn:aws:secretsmanager:us-east-2:043699392309:secret:voiceseek/prod/*"
    },
    {
      "Sid": "ReadBackendParameters",
      "Effect": "Allow",
      "Action": [
        "ssm:GetParameter",
        "ssm:GetParameters",
        "ssm:GetParametersByPath"
      ],
      "Resource": "arn:aws:ssm:us-east-2:043699392309:parameter/voiceseek/prod/*"
    },
    {
      "Sid": "UseProdCMKViaAuthorizedServices",
      "Effect": "Allow",
      "Action": [
        "kms:Decrypt",
        "kms:DescribeKey",
        "kms:GenerateDataKey",
        "kms:GenerateDataKeyWithoutPlaintext"
      ],
      "Resource": "arn:aws:kms:us-east-2:043699392309:key/2c0f4c51-bd14-4da7-8aa7-e2cd8542cbb9",
      "Condition": {
        "StringEquals": {
          "kms:ViaService": [
            "secretsmanager.us-east-2.amazonaws.com",
            "s3.us-east-2.amazonaws.com",
            "ec2.us-east-2.amazonaws.com"
          ]
        }
      }
    }
  ]
}
```
> [!TIP]
> **Interview Gold — Why `kms:GenerateDataKey` on Backend (while Frontend only had `GenerateDataKeyWithoutPlaintext`)?**  
> When Backend NestJS uploads call recordings or CSV exports (`s3:PutObject`) to an **SSE-KMS encrypted S3 bucket (`voiceseek-prod-media-043699392309`)**, S3 must call **`kms:GenerateDataKey`** on your role's behalf to generate a per-object encryption key! Without `kms:GenerateDataKey`, every S3 upload to a KMS-encrypted bucket fails with `403 AccessDenied`!

---

## Verification & Immediate Next Step

1. Create **`voiceseek-backend-ec2-role`** with **`AmazonSSMManagedInstanceCore`** and **`CloudWatchAgentServerPolicy`**.
2. Open the created role → **`Permissions`** tab → **`Add permissions`** → **`Create inline policy`** → **`JSON`**, paste the JSON above, and save as **`voiceseek-backend-secrets-deploy-kms-policy`**.
3. Send a screenshot of **`voiceseek-backend-ec2-role`** showing **`Permissions policies (3)`** attached to proceed to **Mini-Step `3.2c`: Create `voiceseek-dialer-ec2-role`**!
