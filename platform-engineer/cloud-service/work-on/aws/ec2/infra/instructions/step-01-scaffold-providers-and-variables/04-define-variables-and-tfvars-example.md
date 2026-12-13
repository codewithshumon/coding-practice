# Step 1 — Mini-Step 1.4: Define Typed Variables & Template (`variables.tf`, `terraform.tfvars.example`)

**Folder:** `instructions/step-01-scaffold-providers-and-variables/`  
**Target Files:** [`../../variables.tf`](../../variables.tf), [`../../terraform.tfvars.example`](../../terraform.tfvars.example)  
**Cost:** `$0.00`  
**Previous:** [`03-configure-aws-providers-and-data.md`](./03-configure-aws-providers-and-data.md)  
**Next:** [`../step-02-vpc-and-endpoints/01-define-vpc-and-nine-subnets.md`](../step-02-vpc-and-endpoints/01-define-vpc-and-nine-subnets.md)

---

## 1. What You Need to Do

1. In `variables.tf`, declare reusable defaults (`aws_region`, `project_name`, `environment`, `vpc_cidr`, `domain_name`, `github_repo`, `monthly_budget_limit_usd`) and required inputs (`acm_certificate_arn`, `golden_ami_id`, `github_connection_arn`, `alert_email`, plus `db_password` with `sensitive = true`).
2. In `terraform.tfvars.example`, provide safe copy-ready values excluding `db_password` (documented via `export TF_VAR_db_password="..."`).

---

## 2. Why We Are Doing It

* Separating code (`.tf`) from environment config (`terraform.tfvars`) lets the exact same blueprint deploy `staging` or `prod` cleanly.
* **`sensitive = true`** prevents `db_password` from printing in `terraform plan`/`apply` CI logs — paired with `.gitignore` + `TF_VAR_db_password` in RAM so plaintext passwords never hit disk or Git.

---

## 3. What Will Happen After Doing It

* `terraform validate` verifies all variable types across every `.tf` file even before `terraform.tfvars` exists.
* At `plan`/`apply` time, any teammate can run `cp terraform.tfvars.example terraform.tfvars` and inject `TF_VAR_db_password` safely.
