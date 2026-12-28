# Terraform Variables & Outputs (Typing, Validation, `sensitive` & `.tfvars`)

## Short Summary (TL;DR)
* **What it is:** **Input variables (`variable`)** parameterize Terraform configs for reuse across environments; **outputs (`output`)** expose computed values (VPC IDs, ALB DNS, endpoints) to callers, CI, or other stacks.
* **How it works:** Variables support strict **types** (`string`, `number`, `bool`, `list`, `map`, `object`), defaults, **`validation {}`** rules, **`sensitive = true`** masking, and `.tfvars` / `TF_VAR_*` overrides.
* **Real-world production use:** Reusing one codebase with `dev.tfvars` and `prod.tfvars`, validating CIDR/env names up front, and exporting endpoints cleanly via `terraform output -raw alb_dns`.
* **Cost:** **`$0.00` (Free)**.

---

## 1. Input Variable Hygiene
Never pass secrets via committed `*.tfvars` files! Even with **`sensitive = true`** (which masks CLI stdout), Terraform **still stores the plaintext value inside `terraform.tfstate`**!

---

## 2. How Does It Work?
1. **Precedence Order (lowest → highest):** `default` → env vars (`TF_VAR_env`) → `terraform.tfvars` → `*.auto.tfvars` → `-var-file=prod.tfvars` → `-var="env=prod"`.
2. **Fail-Fast Validation:** Add `validation { condition = contains(["dev","staging","prod"], var.env); error_message = "..." }` to catch typos before calling cloud APIs.
3. **Secrets Best Practice:** Fetch existing secrets via `data` source or Secrets Manager/Vault rather than passing raw passwords into `.tfvars` (and `.gitignore` all `*.tfvars` containing secrets!).

---

## 3. How It Is Used in Real-World Production Apps
* **Stack Composition:** Expose `output "vpc_id"` and `subnet_ids` from the `network` root module so the `eks` stack reads them cleanly via `terraform_remote_state` or SSM.

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
