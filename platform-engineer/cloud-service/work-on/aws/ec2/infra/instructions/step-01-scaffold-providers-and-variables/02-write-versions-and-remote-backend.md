# Step 1 — Mini-Step 1.2: Pin Terraform Engine, AWS Provider & Remote State (`versions.tf`)

**Folder:** `instructions/step-01-scaffold-providers-and-variables/`  
**Target File:** [`../../versions.tf`](../../versions.tf)  
**Cost:** `$0.00`  
**Previous:** [`01-create-infra-gitignore.md`](./01-create-infra-gitignore.md)  
**Next:** [`03-configure-aws-providers-and-data.md`](./03-configure-aws-providers-and-data.md)

---

## 1. What You Need to Do

Configure `versions.tf` with the `terraform {}` block:
* `required_version = ">= 1.9.0"`
* `required_providers` → `aws = { source = "hashicorp/aws", version = "~> 5.80" }`
* Commented production `backend "s3"` template (`bucket`, `key = "ec2/prod/terraform.tfstate"`, `region = "us-east-2"`, `encrypt = true`, `use_lockfile = true`).

---

## 2. Why We Are Doing It

* **Pessimistic Constraint (`~> 5.80`):** Allows safe `5.x` minor/patch upgrades (`5.81`–`5.100+`) while blocking breaking `6.0.0` major releases months later.
* **Native S3 State Locking (`use_lockfile = true` in Terraform `1.10+`):** Prevents two engineers or CI pipelines from running `terraform apply` concurrently and corrupting state — without needing a legacy DynamoDB lock table (`$0.00` extra infrastructure).
* **Why `backend "s3"` starts commented:** Lets `terraform init` and `terraform validate` work immediately offline before you create a remote S3 state bucket.

---

## 3. What Will Happen After Doing It

* Running `terraform init` installs `hashicorp/aws v5.100.0` and writes exact SHA-256 hashes into `.terraform.lock.hcl`.
* When migrating to a team setup later, uncomment `backend "s3"` and run `terraform init -migrate-state`.
