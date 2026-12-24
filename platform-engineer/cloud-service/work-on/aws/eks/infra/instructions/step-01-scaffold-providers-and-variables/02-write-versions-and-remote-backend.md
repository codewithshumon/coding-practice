# Step 1 — Mini-Step 1.2: Write `versions.tf` & Remote State Backend Template

**Folder:** `instructions/step-01-scaffold-providers-and-variables/`  
**Target File:** [`../../versions.tf`](../../versions.tf)  
**Cost:** `$0.00`  
**Previous:** [`01-create-infra-gitignore.md`](./01-create-infra-gitignore.md)  
**Next:** [`03-configure-aws-and-k8s-providers.md`](./03-configure-aws-and-k8s-providers.md)

---

## 1. What You Need to Do

Pin Terraform `>= 1.10.0` and all 5 providers required by the EKS + Helm stack:

```hcl
terraform {
  required_version = ">= 1.10.0"

  required_providers {
    aws        = { source = "hashicorp/aws", version = "~> 5.80" }
    kubernetes = { source = "hashicorp/kubernetes", version = "~> 2.35" }
    helm       = { source = "hashicorp/helm", version = "~> 2.17" }
    random     = { source = "hashicorp/random", version = "~> 3.6" }
    http       = { source = "hashicorp/http", version = "~> 3.4" }
  }
}
```

*(A commented S3 backend block using Terraform 1.10+ native `use_lockfile = true` is included so you can enable team remote state later without DynamoDB.)*

---

## 2. Why We Are Doing It

* **`helm ~> 2.17`:** Uses the stable `kubernetes {}` block syntax (Helm provider v3 changed block syntax to an attribute). Pinning prevents surprise breaking upgrades on `terraform init`.
* **`kubernetes ~> 2.35`:** Manages Kubernetes resources (`StorageClass`, `ConfigMap`, `Role`, `RoleBinding`, `Ingress`) natively in Terraform.
* **`random ~> 3.6`:** Auto-generates strong RDS passwords when `var.db_password` is left blank.
* **`http ~> 3.4`:** Fetches AWS's official public `us-east-2-bundle.pem` RDS CA certificate directly into the `rds-ca-bundle` `ConfigMap` — baking in the Phase 1 TLS fix automatically!

---

## 3. What Will Happen After Doing It

* Running `terraform init` later downloads matching, verified versions of all 5 providers and locks their checksums in `.terraform.lock.hcl`.
