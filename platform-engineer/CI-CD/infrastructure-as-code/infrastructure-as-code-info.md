# Infrastructure as Code (Terraform, OpenTofu & Ansible)

## Short Summary (TL;DR)
* **What it is:** Managing cloud networks, Kubernetes clusters, databases, and server configs using **version-controlled code** instead of manual Console clicks ("ClickOps")—primarily **Terraform / OpenTofu** (provisioning) and **Ansible** (OS/config management).
* **How it works:** **Terraform** reads `.tf` HCL files, compares against remote **State** (`terraform.tfstate` stored encrypted & locked in S3/GCS/Blob), shows an exact `terraform plan` diff, and runs `terraform apply`; **Ansible** configures OS packages/services over SSH/SSM idempotently.
* **Real-world production use:** Reproducibly spins up identical `dev`, `staging`, and `prod` VPCs, EKS/AKS/GKE clusters, RDS/Cloud SQL databases, and IAM roles via PR-reviewed `terraform plan` $\rightarrow$ `apply` pipelines.
* **Cost:** **Terraform CLI, OpenTofu, and Ansible are `$0.00` (Free)**; HCP Terraform (Cloud) is free up to 500 managed resources, then `$0.00014/resource-hour`.

---

## 1. What Is Infrastructure as Code (IaC)?
* **Terraform / OpenTofu (Declarative Provisioning):** Creates cloud infrastructure (VPC, EKS, RDS, IAM, DNS) and tracks state.
* **Ansible (Configuration Management):** Idempotently installs packages, configures Linux hardening, and manages VMs without agents.

---

## 2. How Does It Work?
1. **Remote State + Locking:** Never keep `terraform.tfstate` on your laptop! Store it in **S3** (with `use_lockfile = true` or DynamoDB), **GCS**, or **Azure Blob** so teammates don't corrupt state.
2. **Modular Structure:** Split `modules/vpc`, `modules/eks`, `modules/rds` reused across `environments/dev` and `environments/prod`.
3. **Drift Detection:** Scheduled CI runs `terraform plan` nightly to alert on manual Console changes.

---

## 3. How It Is Used in Real-World Production Apps
* **PR-Driven Infra Changes:** Open PR $\rightarrow$ CI runs `terraform fmt`, `validate`, `tflint`, `checkov` (security scan), and posts `terraform plan` as a PR comment $\rightarrow$ Merge runs `terraform apply`.

---

## 4. What Is the Cost?
* **OpenTofu / Terraform CLI / Ansible:** **`$0.00` (Free)**.
* **HCP Terraform (SaaS):** Free up to **500 resources**; paid tiers start at `$20/user/mo` or per-resource-hour.
* **Self-Hosted Alternatives (Atlantis / Spacelift / env0):** Atlantis is `$0` open-source on Kubernetes.
