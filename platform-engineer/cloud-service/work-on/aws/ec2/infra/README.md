# VoiceSeek EC2 Stack — How to Use This Terraform Blueprint

This directory contains the complete Terraform Infrastructure-as-Code (`IaC`) blueprint mirroring the VoiceSeek `us-east-2` production EC2 architecture (`T1`–`T7`), step-by-step code guides in [`./instructions/README.md`](./instructions/README.md), the combined master reference ([`voiceseek-ec2-complete-terraform-guide.md`](./instructions/voiceseek-ec2-complete-terraform-guide.md)), and the live deployment walkthrough in [`./push-aws/README.md`](./push-aws/README.md).

> **Cost Note:** Editing files, running `terraform fmt`, `terraform init`, and `terraform validate` cost **`$0.00`** (no AWS resources are created until you run `terraform apply`).

---

## 1. Prerequisites (One-Time Setup)

1. **AWS CLI configured** for your target account (`043699392309`, region `us-east-2`):
   ```bash
   aws sts get-caller-identity
   ```
2. **Terraform CLI `>= 1.9.0`** installed (`1.10.5+` recommended for native S3 `use_lockfile = true`):
   ```bash
   curl -fsSL https://releases.hashicorp.com/terraform/1.10.5/terraform_1.10.5_linux_amd64.zip -o /tmp/terraform.zip \
     && unzip -o /tmp/terraform.zip -d ~/.local/bin \
     && rm /tmp/terraform.zip \
     && terraform version
   ```
3. **Pre-existing external prerequisites** (things managed outside this stack):
   - Issued ACM wildcard certificate ARN in `us-east-2`
   - Packer-built Golden AMI ID (`ami-...`)
   - Approved AWS CodeConnections GitHub connection ARN

---

## 2. Configure Your Inputs Safely (Never Commit Secrets!)

1. Copy the example variables template to a local, git-ignored `terraform.tfvars`:
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   ```
2. Edit `terraform.tfvars` with your real `acm_certificate_arn`, `golden_ami_id`, `github_connection_arn`, and `alert_email`.
3. Pass `db_password` via environment variable in RAM — **never write it inside `terraform.tfvars` or Git**:
   ```bash
   export TF_VAR_db_password="ReplaceWithStrongPassword!"
   ```

---

## 3. Standard Daily Terraform Workflow

Run these commands from inside this `infra/` folder in order:

```bash
# 1. Check formatting (must return 0 diff)
terraform fmt -check

# 2. Download providers & initialize backend (safe, creates .terraform/ & .terraform.lock.hcl)
terraform init

# 3. Validate syntax & cross-file references ($0.00, no AWS changes)
terraform validate

# 4. Preview exact AWS resources that will be created / modified / destroyed
terraform plan -out=tfplan

# 5. Provision infrastructure in AWS (ONLY run when ready to pay hourly AWS rates!)
terraform apply tfplan
```

> **Note while `T2`–`T7` are in progress:** `terraform validate` requires all referenced resources across `.tf` files to exist (for example, `vpc.tf` in `T2` references `aws_security_group.vpce` which is defined in `T3` `security-waf.tf`). Full `terraform validate` passes cleanly once all steps through `T7` are in place.

---

## 4. Safe Teardown (`$0.00/hr` Cleanup)

When finished testing in AWS, destroy all Terraform-managed resources cleanly in reverse dependency order:

```bash
terraform destroy
```

---

## 5. Production Team Remote State Setup (Optional)

By default, [`versions.tf`](./versions.tf) keeps `backend "s3"` commented so local validation works out of the box without needing an S3 state bucket first. For real team/CI usage:

1. Bootstrap an S3 bucket (`voiceseek-prod-tf-state-043699392309`) with **Versioning** + **Block All Public Access** enabled.
2. Uncomment the `backend "s3"` block in [`versions.tf`](./versions.tf).
3. Run `terraform init -migrate-state` to push local state safely to encrypted S3 with native `.tflock` locking (`use_lockfile = true`).
