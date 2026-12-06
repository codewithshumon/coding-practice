# Terraform (Infrastructure as Code)

## Short Summary (TL;DR)
* **What it is:** HashiCorp's declarative **Infrastructure as Code (IaC)** tool (alongside open-source fork **OpenTofu**) for provisioning and managing cloud infrastructure (VPCs, EKS/AKS/GKE, RDS, IAM, DNS) using `.tf` HCL files.
* **How it works:** Compares `.tf` desired state against **Remote State** (`terraform.tfstate` stored encrypted & locked in S3/GCS/Azure Blob), generates a preview (`terraform plan`), and applies exact creates/updates/destroys (`terraform apply`).
* **Real-world production use:** Builds repeatable `dev`, `staging`, and `prod` cloud environments from reusable Terraform **Modules** via PR-reviewed CI/CD pipelines (`plan` on PR $\rightarrow$ `apply` on merge).
* **Cost:** **Terraform CLI & OpenTofu are `$0.00` (Free)**; HCP Terraform (Cloud SaaS) is free up to 500 managed resources, then `$0.00014/resource-hour`.

---

## 1. What Is Terraform?
**Terraform** turns cloud infrastructure into version-controlled, peer-reviewed code—eliminating manual AWS/Azure/GCP Console clicks ("ClickOps") and enabling instant environment recreation.

---

## 2. How Does It Work?
1. **Providers:** Plugins for AWS, Azure, GCP, Kubernetes, Helm, Cloudflare, GitHub.
2. **Remote State + Locking:** Always store `terraform.tfstate` in S3 (`use_lockfile = true` or DynamoDB), GCS, or Azure Blob—never commit state to Git (it contains sensitive values!).
3. **Reusable Modules:** `modules/vpc`, `modules/eks`, `modules/rds` shared across `environments/dev` and `environments/prod`.

---

## 3. How It Is Used in Real-World Production Apps
* **CI-Driven IaC:** PR triggers `terraform fmt -check`, `tflint`, `checkov`/`trivy config`, and posts `terraform plan` to the PR; merging to `main` runs `terraform apply` using OIDC.

---

## 4. What Is the Cost?
* **Terraform CLI / OpenTofu / Atlantis:** **`$0.00` (Free)**.
* **HCP Terraform:** Free up to 500 resources.
