# Step 1 — Mini-Step 1.3: Configure AWS Providers, `default_tags` & Data Lookups (`providers.tf`)

**Folder:** `instructions/step-01-scaffold-providers-and-variables/`  
**Target File:** [`../../providers.tf`](../../providers.tf)  
**Cost:** `$0.00`  
**Previous:** [`02-write-versions-and-remote-backend.md`](./02-write-versions-and-remote-backend.md)  
**Next:** [`04-define-variables-and-tfvars-example.md`](./04-define-variables-and-tfvars-example.md)

---

## 1. What You Need to Do

Define two `provider "aws"` blocks and two read-only `data` sources inside `providers.tf`:
1. Default `provider "aws"` (`region = var.aws_region`) with `default_tags { tags = { Project, Environment, ManagedBy = "terraform" } }`.
2. Aliased `provider "aws"` (`alias = "us_east_1"`, `region = "us-east-1"`) repeating `default_tags`.
3. `data "aws_caller_identity" "current" {}`
4. `data "aws_availability_zones" "available" { state = "available" }`

---

## 2. Why We Are Doing It

* **`default_tags`:** Stamps `Project`, `Environment`, and `ManagedBy = "terraform"` onto every taggable AWS resource automatically — zero forgotten FinOps tags across 80+ resources.
* **`alias = "us_east_1"`:** CloudFront ACM SSL certificates strictly require `us-east-1`; aliased providers do **not** inherit `default_tags`, so repeating `default_tags` keeps global/edge resources tagged too.
* **`data` Lookups:** Dynamically resolve your AWS Account ID (`043699392309`) and healthy Availability Zones (`us-east-2a/2b/2c`) at plan time so zero `.tf` files hardcode account IDs or region AZs.

---

## 3. What Will Happen After Doing It

* Every resource in `T2`–`T7` inherits FinOps tags automatically and references `data.aws_caller_identity.current.account_id` and `data.aws_availability_zones.available.names`.
* **AWS changes made:** None (`$0.00`) — `data` blocks are strictly read-only.
