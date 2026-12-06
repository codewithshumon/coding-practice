# AWS ECR (Elastic Container Registry)

## Short Summary (TL;DR)
* **What it is:** AWS's private, managed **OCI/Docker container image & Helm chart registry** (the cloud production equivalent of your local `localhost:5001` registry).
* **How it works:** CI/CD (GitHub Actions via OIDC or Jenkins) authenticates with `aws ecr get-login-password`, builds images with BuildKit, pushes to `<account>.dkr.ecr.<region>.amazonaws.com/<repo>:<tag>`, and EKS worker nodes pull images seamlessly via IAM.
* **Real-world production use:** Stores immutable `sha-<commit>` application images (`node-api`, `python-api`, `go-api`) and Helm charts, enforces **immutable image tags**, runs vulnerability scanning, and auto-cleans old images with Lifecycle Policies.
* **Cost:** **`$0.10/GB-month`** for stored images; **pulling images from ECR to EKS/EC2 in the same AWS region is `$0.00` (free!)** (internet egress is `~$0.09/GB`).

---

## 1. What Is ECR?
**Amazon Elastic Container Registry (ECR)** stores private Docker/OCI images and OCI Helm charts securely inside your AWS account with IAM-based access control and S3-backed high durability.

---

## 2. How Does It Work?
1. **Authentication:** No static Docker Hub passwords—CI/CD or EKS nodes use IAM to fetch a temporary 12-hour auth token (`aws ecr get-login-password`).
2. **Push & Scan:** BuildKit pushes `node-api:sha-a1b2c3d`; ECR can automatically scan OS/app packages for CVEs (Basic scanning free, or Amazon Inspector Enhanced scanning).
3. **Immutable Tags & Lifecycle Policies:**
   * **Tag Immutability (`IMMUTABLE`):** Blocks overwriting an existing tag like `1.0.1` or `sha-a1b2c3d`.
   * **Lifecycle Policy:** Automatically deletes untagged images after 7 days and keeps only the last 20–30 tagged images so storage bills don't grow forever.

---

## 3. How It Is Used in Real-World Production Apps
* **GitHub Actions / Jenkins $\rightarrow$ ECR $\rightarrow$ Argo CD $\rightarrow$ EKS:** Replaces `localhost:5001` in `values.yaml` with `123456789012.dkr.ecr.us-east-1.amazonaws.com/node-api`.
* **Pull-Through Cache:** Caches Docker Hub / `ghcr.io` / `registry.k8s.io` images inside ECR so EKS never hits Docker Hub rate limits.
* **Production Best Practices:**
  * Enable **`image_tag_mutability = "IMMUTABLE"`** on every production ECR repo.
  * Attach a **Lifecycle Policy** to expire old images automatically.
  * Add **ECR VPC Endpoints** (`ecr.api`, `ecr.dkr`, + S3 Gateway) so private EKS nodes pull images without paying NAT Gateway `$0.045/GB` fees!

---

## 4. What Is the Cost?
* **Storage:** **`$0.10/GB-month`** (e.g., 50 GB of images = `$5/month`).
* **Data Transfer (EKS/EC2 in same region):** **`$0.00/GB` (Free!)**.
* **Data Transfer (Cross-region or Internet):** `~$0.02–$0.09/GB`.
* **Scanning:** Basic Clair scan on push is **free**; Amazon Inspector Enhanced continuous scanning is `$0.09` per image scan/push.

**Free Tier:** 500 MB/month of private storage for the first 12 months (plus 50 GB/month free on ECR Public).
