# Mini-Step 3.2c: Create Least-Privilege Dialer EC2 IAM Role (`voiceseek-dialer-ec2-role`)

**Step:** Step 3 — IAM Roles, KMS Encryption, IMDSv2 & Secrets Manager (`step-03-iam-kms-secrets`)  
**Mini-Step:** `3.2c`  
**Previous:** [03-create-backend-iam-role.md](./03-create-backend-iam-role.md) (`voiceseek-backend-ec2-role` — `Permissions policies (3)`)  
**Next:** `05-create-secrets-and-parameters.md` (Sub-parts `3.3` IMDSv2 Reference + `3.4` Secrets Manager & SSM Parameter Store)

---

## Where to Go in the AWS Console

* **From your current screen (`voiceseek-backend-ec2-role`):** Click **`Roles`** in the top breadcrumb (`IAM / Roles / voiceseek-backend-ec2-role`) or in the left sidebar, then click the orange **`Create role`** button.
* **Keyboard Shortcut (`Alt+S`):** Press `Alt+S` → type `IAM` → **Roles** → **`Create role`**.

---

## Quick Reference Table (`IAM → Create role` + Scoped Inline Policy)

| Phase / Screen | Exact Console Field Name | Value to Put | Cost Impact | Mutability |
|---|---|---|---|---|
| **Step 1: Trusted entity** | **Trusted entity type** | **`AWS service`** | Free | Editable anytime |
| **Step 1: Trusted entity** | **Service or use case** | **`EC2`** → **`EC2`** | Free | Editable anytime |
| **Step 2: Add permissions** | **Managed Policy 1** | Check **`AmazonSSMManagedInstanceCore`** | Free | Detach/attach anytime |
| **Step 2: Add permissions** | **Managed Policy 2** | Check **`CloudWatchAgentServerPolicy`** | Free | Detach/attach anytime |
| **Step 3: Name & create** | **Role name** | `voiceseek-dialer-ec2-role` | Free | **Immutable** |
| **Step 3: Name & create** | **Description** | `Least-privilege EC2 Instance Profile for VoiceSeek Go Dialer (SSM + CloudWatch + Dialer Artifacts + DB/Telephony Secrets; NO JWT secret)` | Free | Mutable anytime |
| **Step 3: Name & create** | **Tags** | `Name = voiceseek-dialer-ec2-role`, `Environment = prod`, `Project = voiceseek`, `Tier = dialer` | Free | Mutable anytime |
| **Post-Create (`Permissions` tab)** | **Add permissions → Create inline policy (JSON)** | Policy name: `voiceseek-dialer-secrets-deploy-kms-policy` (`dialer/*` S3 artifacts, media read/put without delete, ONLY `db` + `telephony` secrets, SSM params, CMK via authorized services) | Free | Mutable anytime |

---

## Field-by-Field Deep Dive

### 1. Tier-by-Tier Least-Privilege Comparison Across All 3 EC2 Roles

| Capability | `voiceseek-frontend-ec2-role` | `voiceseek-backend-ec2-role` | `voiceseek-dialer-ec2-role` |
|---|---|---|---|
| **SSM Session Manager & CloudWatch** | Yes | Yes | Yes |
| **S3 Deploy Artifacts Prefix** | `frontend/*` only | `backend/*` only | `dialer/*` only |
| **S3 Media Bucket** | None | `GetObject` + `PutObject` + `DeleteObject` | `GetObject` + `PutObject` *(no Delete!)* |
| **Secrets Manager Access** | **ZERO** | All `voiceseek/prod/*` (`db`, `jwt`, `telephony`) | **ONLY** `db*` & `telephony*` *(no `jwt`!)* |
| **KMS CMK `ViaService`** | `s3`, `ec2` only *(no `secretsmanager`!)* | `secretsmanager`, `s3`, `ec2` | `secretsmanager`, `s3`, `ec2` |

### 2. Why Exclude `voiceseek/prod/jwt` & `s3:DeleteObject` from Dialer?
* The Go Power Dialer (`:8080`) makes outbound PSTN/AI calls, reads/writes call state to PostgreSQL/Redis, and uploads call recordings—it **never** issues user login JWTs (`voiceseek/prod/jwt`) and **never** deletes user files (`s3:DeleteObject`). Scoping its IAM policy strictly to `db*` & `telephony*` enforces true microservice least privilege.

### 3. Scoped Inline Policy JSON (`voiceseek-dialer-secrets-deploy-kms-policy`)
```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "ReadDialerDeployArtifacts",
      "Effect": "Allow",
      "Action": [
        "s3:GetObject",
        "s3:GetObjectVersion"
      ],
      "Resource": "arn:aws:s3:::voiceseek-prod-deploy-artifacts-043699392309/dialer/*"
    },
    {
      "Sid": "ListDialerArtifactsPrefix",
      "Effect": "Allow",
      "Action": "s3:ListBucket",
      "Resource": "arn:aws:s3:::voiceseek-prod-deploy-artifacts-043699392309",
      "Condition": {
        "StringLike": {
          "s3:prefix": ["dialer/*"]
        }
      }
    },
    {
      "Sid": "ReadWriteDialerMediaObjects",
      "Effect": "Allow",
      "Action": [
        "s3:GetObject",
        "s3:PutObject"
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
      "Sid": "ReadDialerSecretsOnly",
      "Effect": "Allow",
      "Action": [
        "secretsmanager:GetSecretValue",
        "secretsmanager:DescribeSecret"
      ],
      "Resource": [
        "arn:aws:secretsmanager:us-east-2:043699392309:secret:voiceseek/prod/db*",
        "arn:aws:secretsmanager:us-east-2:043699392309:secret:voiceseek/prod/telephony*"
      ]
    },
    {
      "Sid": "ReadDialerParameters",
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

---

## Verification & Immediate Next Step

1. Create **`voiceseek-dialer-ec2-role`** with **`AmazonSSMManagedInstanceCore`** and **`CloudWatchAgentServerPolicy`**.
2. Open the created role → **`Permissions`** tab → **`Add permissions`** → **`Create inline policy`** → **`JSON`**, paste the JSON above, and save as **`voiceseek-dialer-secrets-deploy-kms-policy`**.
3. Send a screenshot of **`voiceseek-dialer-ec2-role`** showing **`Permissions policies (3)`** attached — next up is **Sub-part `3.3` & `3.4` (Secrets Manager + SSM Parameter Store)**!
