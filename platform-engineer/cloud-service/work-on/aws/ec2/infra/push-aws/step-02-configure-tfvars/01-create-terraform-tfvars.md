# Step 2 — Mini-Step 2.1: Create & Fill Local `terraform.tfvars`

**Folder:** `push-aws/step-02-configure-tfvars/`  
**Cost:** `$0.00` (local file only)  
**Previous:** [`../step-01-prerequisites/04-prepare-golden-ami-with-packer.md`](../step-01-prerequisites/04-prepare-golden-ami-with-packer.md)  
**Next:** [`02-export-db-password-env-var.md`](./02-export-db-password-env-var.md)

---

## 1. What You Need to Do

Inside `/mnt/D/acoscale-company/voiceseek/infra`:

```bash
cd /mnt/D/acoscale-company/voiceseek/infra
cp terraform.tfvars.example terraform.tfvars
nano terraform.tfvars
```

Update these **3 prerequisite values** in `terraform.tfvars` with the real IDs/ARNs from Step 1 (keep `aws_region`, `project_name`, `environment`, `vpc_cidr`, `domain_name`, `github_repo`, `alert_email`, `monthly_budget_limit_usd` as shown unless changing them):
* `acm_certificate_arn = "arn:aws:acm:us-east-2:043699392309:certificate/..."`
* `golden_ami_id = "ami-..."`
* `github_connection_arn = "arn:aws:codeconnections:us-east-2:043699392309:connection/..."`

Verify `terraform.tfvars` is ignored by Git:

```bash
git status --short
```

---

## 2. Why We Are Doing It

* `variables.tf` marks `acm_certificate_arn`, `golden_ami_id`, `github_connection_arn`, `alert_email`, and `db_password` as **required inputs** (no `default`).
* Keeping environment-specific IDs in a git-ignored `terraform.tfvars` lets `terraform.tfvars.example` stay safely in Git while your local file holds your real account values.

---

## 3. What Will Happen After Doing It

* `terraform.tfvars` exists locally on your machine and Terraform loads it automatically on `plan` and `apply`.
* `git status --short` will **NOT** list `terraform.tfvars` because [`../.gitignore`](../.gitignore) blocks `*.tfvars`.
