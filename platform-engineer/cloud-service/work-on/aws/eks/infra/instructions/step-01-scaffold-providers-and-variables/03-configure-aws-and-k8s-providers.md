# Step 1 — Mini-Step 1.3: Configure AWS, Kubernetes & Helm Providers

**Folder:** `instructions/step-01-scaffold-providers-and-variables/`  
**Target File:** [`../../providers.tf`](../../providers.tf)  
**Cost:** `$0.00`  
**Previous:** [`02-write-versions-and-remote-backend.md`](./02-write-versions-and-remote-backend.md)  
**Next:** [`04-define-variables-and-tfvars-example.md`](./04-define-variables-and-tfvars-example.md)

---

## 1. What You Need to Do

Configure `aws` (with `default_tags` including `Stack = "eks"`), an optional `us_east_1` alias, plus `kubernetes` and `helm` providers authenticated via the **`aws eks get-token` `exec` plugin**, and shared data sources (`aws_caller_identity`, `aws_availability_zones`).

---

## 2. Why We Are Doing It

* **Why `exec` instead of `data.aws_eks_cluster_auth`:** `data.aws_eks_cluster_auth` fetches a single token valid for only **15 minutes** — long `terraform apply` runs installing Karpenter, LBC, ESO, Jenkins, and Prometheus can fail mid-way with `Unauthorized`! The `exec` plugin calls `aws eks get-token` dynamically every time a fresh token is needed.
* **`default_tags`:** Tags every taggable AWS resource automatically with `Project`, `Environment`, `Stack = "eks"`, and `ManagedBy = "terraform"` for FinOps cost tracking and safe cleanup.

---

## 3. What Will Happen After Doing It

* Every AWS, Kubernetes, and Helm resource in later steps inherits consistent authentication and cost-allocation tags automatically.
* Note: `terraform validate` completes cleanly once `eks-cluster.tf` (`aws_eks_cluster.this`) is written in Step 4.
