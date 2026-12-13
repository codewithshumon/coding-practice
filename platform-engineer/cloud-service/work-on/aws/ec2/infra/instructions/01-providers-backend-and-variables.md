# Mini-Step T1: Terraform Scaffold, Providers, Remote State & Variables

**Track:** Traditional EC2 Without Docker — Terraform IaC Blueprint (`ec2/infra/`)  
**Mini-Step:** `T1` of `T7`  
**Code Locations (Kept in Sync):**
- `/mnt/D/acoscale-company/voiceseek/infra/`
- `/mnt/D/coding-practice/platform-engineer/cloud-service/work-on/aws/ec2/infra/`  
**Next:** `02-vpc-subnets-nat-and-endpoints.md` (`vpc.tf`)

---

## Quick Reference Table (`T1` Files)

| File | Purpose | Key Production Practice |
|---|---|---|
| [`.gitignore`](/mnt/D/coding-practice/platform-engineer/cloud-service/work-on/aws/ec2/infra/.gitignore) | Blocks `.terraform/`, `*.tfstate*`, `*.tfvars` | State files contain plaintext DB passwords & secrets — **never** commit state or real `.tfvars` to Git! Commit `.terraform.lock.hcl` & `terraform.tfvars.example`. |
| [`versions.tf`](/mnt/D/coding-practice/platform-engineer/cloud-service/work-on/aws/ec2/infra/versions.tf) | Pins Terraform `>= 1.9.0`, `hashicorp/aws ~> 5.80`, remote S3 backend template | `~> 5.80` lets `5.x` patch/minor updates work without breaking `6.0` changes. Commented `backend "s3"` shows native `use_lockfile = true` state locking. |
| [`providers.tf`](/mnt/D/coding-practice/platform-engineer/cloud-service/work-on/aws/ec2/infra/providers.tf) | Configures `aws` (`us-east-2`) + `default_tags` + `us_east_1` alias | **`default_tags`** automatically injects `Project`, `Environment`, `ManagedBy=terraform` onto every AWS resource — zero forgotten FinOps tags! |
| [`variables.tf`](/mnt/D/coding-practice/platform-engineer/cloud-service/work-on/aws/ec2/infra/variables.tf) | Typed input variables (`string`, `sensitive = true`) | Marking `db_password` as **`sensitive = true`** hides its value from `terraform plan` / `apply` terminal logs. |
| [`terraform.tfvars.example`](/mnt/D/coding-practice/platform-engineer/cloud-service/work-on/aws/ec2/infra/terraform.tfvars.example) | Non-secret example values | Secrets like `db_password` are injected at runtime via **`export TF_VAR_db_password=...`**. |

---

## Deep Dive: Every Block Explained

1. **`required_providers` & `.terraform.lock.hcl`:**
   - Why pin `~> 5.80`? If a teammate runs `terraform init` 6 months from now without version constraints, AWS provider `6.x` could introduce breaking resource changes. Pinning `~> 5.80` + committing `.terraform.lock.hcl` guarantees deterministic builds across laptops and CI/CD.
2. **Remote State (`backend "s3"`):**
   - Local `terraform.tfstate` only works for 1 developer on 1 laptop. Real teams store state in an encrypted S3 bucket with Versioning + State Locking (`use_lockfile = true` in Terraform `>= 1.10`) so two engineers running `terraform apply` simultaneously cannot corrupt infrastructure.
3. **`data "aws_caller_identity"` & `data "aws_availability_zones"`:**
   - Avoids hardcoding Account ID (`043699392309`) or AZ names (`us-east-2a/2b/2c`) inside IAM policies and Subnets!

---

## Optional Local Setup (`$0.00` — No AWS Resources Created)
Install Terraform CLI on Linux (`amd64`) so you can run `terraform fmt -check` and `terraform validate` locally:

```bash
curl -fsSL https://releases.hashicorp.com/terraform/1.10.5/terraform_1.10.5_linux_amd64.zip -o /tmp/terraform.zip && unzip -o /tmp/terraform.zip -d ~/.local/bin && rm /tmp/terraform.zip && terraform version
```
