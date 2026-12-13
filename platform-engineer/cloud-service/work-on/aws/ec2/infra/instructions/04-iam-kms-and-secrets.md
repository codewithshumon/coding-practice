# Mini-Step T4: KMS CMK, Least-Privilege EC2 IAM Roles, Secrets Manager & SSM

**Track:** Traditional EC2 Without Docker — Terraform IaC Blueprint (`ec2/infra/`)  
**Mini-Step:** `T4` of `T7`  
**Code Locations (Kept in Sync):**
- `/mnt/D/acoscale-company/voiceseek/infra/iam-kms-secrets.tf`
- `/mnt/D/coding-practice/platform-engineer/cloud-service/work-on/aws/ec2/infra/iam-kms-secrets.tf`  
**Previous:** [`03b-run-fmt-init-and-validate.md`](./03b-run-fmt-init-and-validate.md) (`terraform fmt`/`init`/`validate`)  
**Next:** `05-s3-rds-and-elasticache.md` (`storage-data.tf`)

---

## Quick Reference Table (`iam-kms-secrets.tf` Resources)

| Resource Block | What It Provisions | Key Production Practice |
|---|---|---|
| `aws_kms_key.main` + `aws_kms_alias.main` | CMK `alias/voiceseek-prod-kms` with `enable_key_rotation = true` (365d) | Grants **`AWSServiceRoleForAutoScaling`** key permissions + `kms:CreateGrant` (`kms:GrantIsForAWSResource = true`) so ASGs can launch KMS-encrypted Golden AMIs! |
| `aws_iam_role.ec2` + `aws_iam_instance_profile.ec2` (`for_each`) | 3 EC2 roles + Instance Profiles (`frontend`, `backend`, `dialer`) | In Console, creating an EC2 role auto-creates an Instance Profile; **in Terraform, you MUST create `aws_iam_instance_profile` explicitly** for Launch Templates! |
| `aws_iam_role_policy_attachment.ec2_managed` | Attaches `AmazonSSMManagedInstanceCore` + `CloudWatchAgentServerPolicy` to all 3 roles | Uses `setproduct(...)` in `locals` so 1 resource attaches both AWS managed policies across all 3 tiers cleanly. |
| `data.aws_iam_policy_document.ec2_scoped` + `aws_iam_role_policy.ec2_scoped` | Tier-isolated inline policies (`frontend/*` vs `backend/*` vs `dialer/*`) | Uses `kms:ViaService` conditions (`s3`, `ec2`, `secretsmanager`) — Frontend gets **zero** `secretsmanager` access and Dialer gets **zero** `jwt` secret or S3 `DeleteObject` access. |
| `aws_secretsmanager_secret.app` | `voiceseek/prod/jwt` and `voiceseek/prod/telephony` encrypted with CMK | Creates **only the secret containers** in Terraform — values are populated out-of-band via CLI/Console so real API keys never touch Git or `terraform.tfstate`! |
| `aws_ssm_parameter.app` (`for_each`) | 4 `$0.00` Standard `String` parameters (`/cors-origin`, `/dialer-concurrency`, `/log-level`, `/frontend/api-url`) | Non-secret config tuned without rebuilding AMIs (`/voiceseek/prod/dialer-url` is added in `T6` once the Internal ALB exists). |

---

## Deep Dive: Critical Terraform Patterns in `iam-kms-secrets.tf`

1. **Why Terraform Needs `aws_iam_instance_profile` Explicitly:**
   - AWS Console hides Instance Profiles by auto-creating one behind the scenes whenever you create an IAM Role for EC2. In Terraform, `aws_launch_template` (`T6`) rejects a Role ARN and strictly requires an `aws_iam_instance_profile` ARN.
2. **Why `data "aws_iam_policy_document"` Beats Raw `jsonencode()` or Heredoc JSON:**
   - Using `data "aws_iam_policy_document"` + `dynamic "statement"` gives compile-time validation inside `terraform validate`, handles commas/arrays cleanly, and lets all 3 tiers (`frontend`, `backend`, `dialer`) share one policy template driven by `local.ec2_tiers`.
3. **Why Secret Values Are NOT Hardcoded in `aws_secretsmanager_secret`:**
   - Anything written inside `aws_secretsmanager_secret_version` gets stored in **plaintext inside `terraform.tfstate`**. Creating the secret container in Terraform and setting the secret JSON out-of-band (or via rotation) keeps API keys out of both Git and Terraform state.
4. **Why `recovery_window_in_days = 0` Here:**
   - In dev/lab environments where you run `terraform apply` and `terraform destroy` repeatedly, AWS's default `30`-day secret recovery window blocks re-creating `voiceseek/prod/jwt` with the same name (`InvalidRequestException: marked for deletion`). Setting `0` allows instant destroy & recreate during testing (in real prod, keep `7`–`30` days!).
