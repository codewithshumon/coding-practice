# Terraform IAM Instance Profiles, KMS Grants, `kms:ViaService` & Secrets Hygiene Q&A

**Provider:** Terraform (`hashicorp/aws`) + `AWS IAM` / `AWS KMS` / `Secrets Manager` / `SSM Parameter Store`  
**Topic:** Explicit `aws_iam_instance_profile`, `AWSServiceRoleForAutoScaling` KMS Key Policy Grants, `setproduct` Policy Attachments, `kms:ViaService` Conditions, and Keeping Secrets Out of `terraform.tfstate`

---

## Q1: Why must Terraform explicitly create `aws_iam_instance_profile` and grant `AWSServiceRoleForAutoScaling` in the KMS key policy, how does `kms:ViaService` isolate `frontend` vs `backend` vs `dialer`, and why should secret values never be placed in `aws_secretsmanager_secret_version` inside `.tf` files?

### Short Summary

Unlike the AWS Console — which silently creates an Instance Profile behind the scenes when you create an EC2 IAM Role — **Terraform separates `aws_iam_role` and `aws_iam_instance_profile` into two explicit resources** because an EC2 Launch Template attaches an Instance Profile ARN, not a Role ARN.

Inside [`iam-kms-secrets.tf`](file:///mnt/D/acoscale-company/voiceseek/infra/iam-kms-secrets.tf#L88-L135), the KMS CMK policy **must** explicitly trust **`AWSServiceRoleForAutoScaling`** (`kms:Decrypt`, `kms:GenerateDataKey*`, `kms:CreateGrant` with `kms:GrantIsForAWSResource = true`) — otherwise EC2 Auto Scaling fails to launch instances backed by KMS-encrypted Golden AMIs. Meanwhile, **`kms:ViaService`** locks down *which AWS service* can use the CMK on behalf of each tier, and omitting `aws_secretsmanager_secret_version` keeps API keys out of Git and plaintext `terraform.tfstate`.

---

### Detailed Explanation

#### 1. Easy Mental Model: The ID Badge Holder + Key Valet + Locked Safe

* **`aws_iam_role` vs `aws_iam_instance_profile` = Badge vs Plastic Badge Holder:**
  * The **IAM Role** defines *permissions* (who you are and what you can touch).
  * The **Instance Profile** is the *plastic lanyard/holder* that clips onto an EC2 Launch Template (`iam_instance_profile`). The AWS Console auto-staples the holder for you; Terraform makes you declare both!
* **`AWSServiceRoleForAutoScaling` KMS Grant = Giving the Night Valet Permission:**
  * Even if your Backend EC2 role owns the KMS key, **EC2 Auto Scaling itself** (acting via AWS's service-linked role `AWSServiceRoleForAutoScaling`) is the one spinning up the VM and unlocking the encrypted root EBS volume *before* the EC2 finishes booting. Without that grant in the **KMS Key Policy**, the launch fails immediately!
* **`kms:ViaService` = "You May Use This Key ONLY Through These Doors":**
  * Frontend EC2 needs `kms:Decrypt` so S3 (`deploy-artifacts/frontend/*`) and EBS work — **but** setting `kms:ViaService = ["s3.us-east-2.amazonaws.com", "ec2.us-east-2.amazonaws.com"]` guarantees Frontend **cannot** use that same KMS permission via `secretsmanager.us-east-2.amazonaws.com`!
* **Secret Container vs `secret_string` = Building the Safe vs Writing the Combination on the Blueprint:**
  * Terraform creates the empty KMS-encrypted Secrets Manager container (`voiceseek/prod/jwt`, `voiceseek/prod/telephony`), while real keys are injected out-of-band so plaintext API tokens never enter `.tf` files or `terraform.tfstate`.

---

#### 2. How `iam-kms-secrets.tf` Works Under the Hood

1. **`setproduct` + `for_each` for Managed Policies:**
   * Instead of writing 6 separate `aws_iam_role_policy_attachment` blocks (`3` tiers × `2` AWS managed policies `AmazonSSMManagedInstanceCore` & `CloudWatchAgentServerPolicy`), `setproduct(...)` builds a 6-item map (`frontend-ssm`, `frontend-cloudwatch`, etc.) consumed by **one** resource block.
2. **`data "aws_iam_policy_document"` + `dynamic "statement"`:**
   * Evaluates `local.ec2_tiers` at validate/plan time so `frontend` omits Media S3 and Secrets Manager statements completely, `backend` gets full `voiceseek/prod/*` + Media S3 (`Get`/`Put`/`Delete`), and `dialer` gets only `db*`/`telephony*` secrets + Media `Get`/`Put` (no `DeleteObject`, no `jwt`).
3. **KMS Key Policy (`data.aws_iam_policy_document.kms`):**
   * Grants `arn:aws:iam::<account_id>:root` (`kms:*`) so IAM policies on your EC2 roles can delegate key access, **plus** explicit `Allow` + `kms:CreateGrant` (`kms:GrantIsForAWSResource = true`) for `AWSServiceRoleForAutoScaling`.
4. **SSM Parameter Store (`$0.00` Standard Tier):**
   * Stores non-secret runtime values (`/cors-origin`, `/dialer-concurrency`, `/log-level`, `/frontend/api-url`) that `fetch-secrets.sh` reads privately via the `ssm` PrivateLink endpoint on boot.

---

#### 3. Explaining Everything We Configured (`iam-kms-secrets.tf`)

| Resource / Pattern | Exact Configuration | Why We Chose It |
|---|---|---|
| **`aws_kms_key.main`** | `enable_key_rotation = true`, `deletion_window_in_days = 7`, ASG SLR grant | 365-day compliance rotation + unlocks encrypted Golden AMI launches in `T6` ASGs. |
| **`aws_iam_instance_profile.ec2`** | `voiceseek-{frontend,backend,dialer}-ec2-profile` | Required explicit bridge between `aws_iam_role.ec2` and `aws_launch_template` (`T6`). |
| **`ec2_managed_attachments`** | `setproduct` (`3` roles × `2` policies) | Zero duplicate attachment blocks; gives every tier zero-SSH SSM + CloudWatch Agent. |
| **`data.aws_iam_policy_document.ec2_scoped`** | Tier-scoped S3 prefixes + `kms:ViaService` conditions | Compile-time validated JSON; enforces strict least privilege across tiers. |
| **`aws_secretsmanager_secret.app`** | `jwt` & `telephony` (`recovery_window_in_days = 0` for lab resets) | Creates encrypted secret containers without leaking secret values into Git or `.tfstate`. |
| **`aws_ssm_parameter.app`** | 4 Standard `String` parameters (`$0.00`) | Instant runtime config tuning without baking new AMIs. |

---

#### 4. How IAM, KMS & Secrets Are Managed in Real-World Production

1. **Bootstrap Empty Secrets in Terraform, Populate via CI / Vault / Rotation:**
   * Real teams either omit `aws_secretsmanager_secret_version` (creating only the secret shell in Terraform) or use `manage_master_user_password = true` for RDS so AWS manages credentials natively with zero human touch.
2. **Never Set `recovery_window_in_days = 0` on True Production Secrets:**
   * `recovery_window_in_days = 0` makes teardown/re-apply fast in training labs, but in real production teams keep `7`–`30` days so an accidental delete doesn't permanently destroy live Stripe/JWT keys.
3. **Separate Terraform `data` Validation vs `apply` Permissions:**
   * Mature CI pipelines split read-only `terraform plan` roles from privileged `terraform apply` roles so PR checks cannot mutate IAM or KMS policies.

---

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — Passing `aws_iam_role.ec2["backend"].arn` to `aws_launch_template`:**
  * Fails at apply time! Launch Templates require **`aws_iam_instance_profile.ec2["backend"].arn`** (or `.name`), not the IAM role ARN.
* **Gotcha 2 — `Client.InvalidKMSKey.InvalidState` on ASG Launch:**
  * Almost always caused by encrypting the Golden AMI with a CMK while forgetting to authorize `AWSServiceRoleForAutoScaling` in the KMS Key Policy!
* **Gotcha 3 — Secrets Manager 6-Character ARN Suffix:**
  * AWS appends `-XXXXXX` to every Secret ARN (`secret:voiceseek/prod/jwt-AbCdEf`). IAM policies must always end with `*` (`secret:voiceseek/prod/*`), never exact-match `secret:voiceseek/prod/jwt`.
