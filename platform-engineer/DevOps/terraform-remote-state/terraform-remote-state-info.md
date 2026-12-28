# Terraform Remote State (S3, GCS, Azure Blob & Team Sharing)

## Short Summary (TL;DR)
* **What it is:** Storing `terraform.tfstate` in a centralized, encrypted, versioned cloud backend (S3, GCS, Azure Blob, or HCP Terraform) instead of on one developer's laptop.
* **How it works:** Configured via a `backend "s3" {}` block (note: backends cannot interpolate variables directly—use partial `-backend-config` or separate root folders per env!).
* **Real-world production use:** Enabling safe team collaboration + CI/CD (`GitHub Actions` / `GitLab CI`) with KMS encryption, S3 versioning, public access blocked, and strict IAM access control.
* **Cost:** **S3 backend costs pennies/month**; HCP Terraform free up to 500 managed resources.

---

## 1. Why Local State Fails Immediately on Teams
With local state on a laptop, two engineers cannot safely run `apply`, CI/CD runners start blind on every job, and losing the laptop destroys your infrastructure map.

---

## 2. How Does It Work?
1. **Production S3 Backend Baseline:**
   ```hcl
   terraform {
     backend "s3" {
       bucket       = "myorg-tfstate-prod"
       key          = "network/terraform.tfstate"
       region       = "us-east-1"
       encrypt      = true
       use_lockfile = true   # Native S3 locking (Terraform >= 1.10)!
     }
   }
   ```
2. **Bucket Protection:** Enable `versioning`, `block_public_access`, `prevent_destroy = true`, and server-side encryption (SSE-KMS/AES256).
3. **Separate Keys/Buckets per Env:** Isolate `prod` state in a dedicated `prod` AWS account so non-prod CI can never read or overwrite prod state!

---

## 3. How It Is Used in Real-World Production Apps
* **Bootstrap Once:** Create the state bucket first with a tiny local bootstrap (or CLI), then migrate via `terraform init -migrate-state`.

---

## 4. What Is the Cost?
* **S3 storage:** **`< $0.10/month`**.
