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
| **T3** | `security-waf.tf` *(Next)* | 7 Chained Security Groups, Isolated Data NACL, AWS WAFv2 (`/webhooks/` rate-limit exclusion) | *Pending `T3`* |
| **T4** | `iam-kms-secrets.tf` | KMS CMK + `AWSServiceRoleForAutoScaling` key policy, 3 Least-Privilege EC2 Roles, Secrets Manager, SSM Params | *Pending `T4`* |
| **T5** | `storage-data.tf` | 3 KMS S3 Buckets, RDS PostgreSQL 16 + Subnet Group, ElastiCache Valkey 9.1.0 | *Pending `T5`* |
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

