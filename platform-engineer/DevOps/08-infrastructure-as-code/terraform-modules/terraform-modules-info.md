# Terraform Modules (Reusable, Versioned Infrastructure Blueprints)

## Short Summary (TL;DR)
* **What it is:** Self-contained, parameterized folders of `.tf` files (`main.tf`, `variables.tf`, `outputs.tf`) that bundle related resources into **one reusable building block** (e.g., `vpc`, `eks`, `rds`).
* **How it works:** Root modules call child modules via `module "vpc" { source = "..."; version = "5.x" }`—either local (`./modules/vpc`), private Git tags (`?ref=v1.2.0`), or the public Terraform Registry.
* **Real-world production use:** Enforcing org-wide security defaults (encrypted S3/RDS, private subnets, IMDSv2) across `dev`, `staging`, and `prod`—DRY, audited, and upgradeable via version bumps!
* **Cost:** **`$0.00` (Free — public `terraform-aws-modules` & private Git modules)**.

---

## 1. Root Module vs Child Module
* **Root Module:** Where you run `terraform init/plan/apply` (e.g., `environments/prod/`). Has `backend` + `provider` blocks.
* **Child Module:** Reusable library (e.g., `modules/rds/`). **Never** put `backend` blocks or hardcoded providers inside child modules!

---

## 2. How Does It Work?
1. **Standard Layout:** `main.tf`, `variables.tf`, `outputs.tf`, `versions.tf`, `README.md` (auto-generated with `terraform-docs`), plus `examples/`.
2. **Pin Module Versions Always:** Reference exact Git tags (`?ref=v2.1.0`) or registry constraints (`version = "~> 5.8"`)—never unpinned `main` branch!
3. **Avoid Over-Abstraction:** Don't wrap a single `aws_s3_bucket` blindly; wrap **opinionated multi-resource patterns** (VPC + subnets + NAT + routes + flow logs + endpoints).

---

## 3. How It Is Used in Real-World Production Apps
* **Golden Modules:** Platform teams publish vetted `terraform-aws-eks` wrappers so product teams spin up compliant clusters in 30 lines of HCL.

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
