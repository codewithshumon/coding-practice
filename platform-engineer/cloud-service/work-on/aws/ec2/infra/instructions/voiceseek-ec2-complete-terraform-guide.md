# VoiceSeek Complete Terraform IaC Blueprint (Master Reference — All Steps `T1`–`T7`)

**Code Repository Directory:** `/mnt/D/acoscale-company/voiceseek/infra/`  
**Step-by-Step Guides & Terraform Mirror Directory:** `/mnt/D/coding-practice/platform-engineer/cloud-service/work-on/aws/ec2/infra/`  
**Region:** `us-east-2` (Ohio) | **Cost of Local Code + `terraform validate`:** `$0.00`

> **How to Use This File:** This single master file combines all Terraform steps (`T1`–`T7`) in one place for fast review and interview prep, while each numbered file (`01-...md` through `07-...md`) breaks down every field one mini-step at a time. All `.tf` files are kept synced in **both** directories above.

---

## Architecture Map (`infra/*.tf`)

| Step | `.tf` File | AWS Services Provisioned | Step Guide |
|---|---|---|---|
| **T1** | `versions.tf`, `providers.tf`, `variables.tf`, `terraform.tfvars.example`, `.gitignore` | Provider pinning, FinOps `default_tags`, S3 remote state template, typed variables | [01-providers-backend-and-variables.md](./01-providers-backend-and-variables.md) |
| **T2** | `vpc.tf` | 3-Tier VPC (`10.0.0.0/16`), 9 Subnets, IGW, NAT GW, 3 Route Tables, S3 + 6 Interface Endpoints, Flow Logs | [02-vpc-subnets-nat-and-endpoints.md](./02-vpc-subnets-nat-and-endpoints.md) |
| **T3** | `security-waf.tf` | 8 Chained Security Groups, Isolated Data NACL, AWS WAFv2 (`/webhooks/` rate-limit exclusion) | [03-security-groups-and-waf.md](./03-security-groups-and-waf.md) |
| **T3b** | *(CLI Check `T1`–`T3`)* | Run `terraform fmt -check`, `terraform init`, `terraform validate` (`$0.00`, local verification) | [03b-run-fmt-init-and-validate.md](./03b-run-fmt-init-and-validate.md) |
| **T4** | `iam-kms-secrets.tf` | KMS CMK + `AWSServiceRoleForAutoScaling` key policy, 3 Least-Privilege EC2 Roles, Secrets Manager, SSM Params | [04-iam-kms-and-secrets.md](./04-iam-kms-and-secrets.md) |
| **T5** | `storage-data.tf` *(Next)* | 3 KMS S3 Buckets, RDS PostgreSQL 16 + Subnet Group, ElastiCache Valkey 9.1.0 | *Pending `T5`* |
| **T6** | `alb-asg.tf` | 3 Target Groups, Public + Internal ALBs, ACM HTTPS:443 + Path Routing, 3 Launch Templates & ASGs | *Pending `T6`* |
| **T7** | `ci-cd-budget.tf`, `outputs.tf` | CodeConnections, CodeBuild (`build` + `deploy`), CodePipeline V2, SNS + AWS Monthly Budget, Outputs | *Pending `T7`* |

---

## Step T1: Providers, Remote State & Variables (`versions.tf`, `providers.tf`, `variables.tf`)
* **`versions.tf`:** Pins `terraform >= 1.9.0` & `hashicorp/aws ~> 5.80` with commented S3 remote state locking (`use_lockfile = true`).
* **`providers.tf`:** Configures `us-east-2` + `us_east_1` alias and enforces `default_tags` (`Project`, `Environment`, `ManagedBy = "terraform"`).
* **`variables.tf` & `.gitignore`:** Uses `sensitive = true` for `db_password` and ignores `*.tfstate*` and `*.tfvars` (committing only `terraform.tfvars.example`).

---

## Step T2: 3-Tier VPC, Subnets, NAT Gateway & VPC Endpoints (`vpc.tf`)
* **`aws_vpc.main`:** `10.0.0.0/16` with `enable_dns_support = true` and `enable_dns_hostnames = true` (required by PrivateLink `private_dns_enabled`).
* **9 Subnets (`for_each`):** 3 Public (`/20`), 3 Private App (`/19`), and 3 Isolated Data (`/21`) across AZs `2a`/`2b`/`2c`.
* **Routing & NAT:** 1 IGW + 1 NAT Gateway (`2a`) + 3 explicit Route Tables (`public → IGW`, `private_app → NAT`, `data → local only`).
* **VPC Endpoints & Flow Logs:** `$0` S3 Gateway Endpoint + 6 PrivateLink Interface Endpoints (`secretsmanager`, `ssm`, `ssmmessages`, `ec2messages`, `logs`, `monitoring`) + SSE-S3 Parquet hourly VPC Flow Logs (30-day lifecycle expiry).

---

## Step T3: Chained Security Groups, Data NACL & AWS WAFv2 (`security-waf.tf`)
* **8 Security Groups (`for_each`):** `alb`, `frontend`, `backend`, `internal_alb`, `dialer`, `rds_proxy`, `db`, and `vpce`, using standalone `aws_vpc_security_group_ingress_rule` / `egress_rule` resources and zero SSH port `22`.
* **Isolated Data NACL (`aws_network_acl.data`):** 14 stateless rules (`8` inbound, `6` outbound) explicitly opening ephemeral return traffic (`1024-65535`) to both `10.0.64.0/18` (`2a+2b`) and `10.0.128.0/19` (`2c`), blocking public subnets and internet (`* DENY`).
* **Regional WAFv2 (`aws_wafv2_web_acl.alb`):** 4 AWS Managed Rule Groups + custom `1,500 req / 5 min` rate-based rule using `not_statement` on `/webhooks/` so Twilio/Telnyx/Stripe callbacks are never rate-limited.

---

## Step T4: KMS CMK, EC2 IAM Roles, Secrets Manager & SSM (`iam-kms-secrets.tf`)
* **KMS CMK (`aws_kms_key.main`):** `alias/voiceseek-prod-kms` with annual rotation (`365d`) and explicit `AWSServiceRoleForAutoScaling` key permissions + `kms:CreateGrant` (`kms:GrantIsForAWSResource = true`).
* **3 Least-Privilege EC2 Roles & Instance Profiles (`for_each`):** `frontend` (no Secrets Manager, `frontend/*` only), `backend` (all `voiceseek/prod/*` secrets + full Media S3), `dialer` (`db` + `telephony` secrets only, no `jwt` or `DeleteObject`), all sharing `AmazonSSMManagedInstanceCore` + `CloudWatchAgentServerPolicy` and `kms:ViaService`.
* **Secrets & Config:** Creates KMS-encrypted `voiceseek/prod/jwt` and `voiceseek/prod/telephony` containers (no secret strings in Git/state!) + 4 `$0.00` Standard SSM parameters.

