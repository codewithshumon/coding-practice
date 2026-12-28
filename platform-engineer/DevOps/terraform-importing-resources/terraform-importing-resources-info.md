# Importing Existing Resources into Terraform (`import {}` & CLI)

## Short Summary (TL;DR)
* **What it is:** Bringing manually created ("ClickOps") cloud resources under Terraform state management **without destroying or recreating them**.
* **How it works:** Use modern declarative **`import {}` blocks** (Terraform ≥ 1.5, plus optional `-generate-config-out=generated.tf`!) or legacy `terraform import <addr> <cloud-id>` to bind live IDs into state.
* **Real-world production use:** Migrating legacy Console-built VPCs, S3 buckets, IAM roles, and RDS databases safely into reviewed Git/Terraform pipelines with **zero downtime**.
* **Cost:** **`$0.00` (Free)**.

---

## 1. Declarative `import {}` Block (Modern Gold Standard)
Unlike legacy CLI `terraform import` (which mutated live state straight from your laptop immediately!), `import {}` blocks are **code-reviewed in PRs**, previewed in `terraform plan`, and applied safely by CI!

---

## 2. How Does It Work?
1. **Workflow (Terraform ≥ 1.5):**
   ```hcl
   import {
     to = aws_s3_bucket.assets
     id = "my-existing-assets-bucket"
   }
   ```
2. **Auto-Generate Skeleton HCL:** Run `terraform plan -generate-config-out=generated.tf`, clean up computed/unneeded attributes, and verify **`terraform plan` reports `0 to add, 0 to change, 0 to destroy`** (or only intentional changes!).
3. **Clean Up:** Once imported into remote state, remove the `import {}` block in a follow-up PR (or leave cleanly—it becomes a no-op).

---

## 3. How It Is Used in Real-World Production Apps
* **Zero-Risk Adoption:** Brownfield companies migrate hundreds of live resources into Terraform without touching running production traffic.

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
