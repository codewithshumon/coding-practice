# Google Artifact Registry

## Short Summary (TL;DR)
* **What it is:** GCP's universal private package and **OCI/Docker container & Helm chart registry** (replaced legacy Container Registry / `gcr.io` — the GCP equivalent of **AWS ECR** / **Azure ACR**).
* **How it works:** CI/CD authenticates via IAM/OIDC (`gcloud auth configure-docker <region>-docker.pkg.dev`), pushes `sha-<commit>` images, and GKE / Cloud Run pull them seamlessly via IAM (`roles/artifactregistry.reader`), with optional **Vulnerability Scanning** and **Cleanup Policies**.
* **Real-world production use:** Stores Docker images (`node-api`, `python-api`, `go-api`), Helm OCI charts, npm/PyPI private packages, and acts as a **Remote Pull-Through Cache** for Docker Hub.
* **Cost:** **`$0.10/GB-month`** for storage (first **0.5 GB/month free**); pulling images to GKE/Cloud Run in the **same region is `$0.00` (free!)**.

---

## 1. What Is Artifact Registry?
**Artifact Registry** is Google Cloud's single regional/multi-regional registry for Docker images, Helm charts, Maven, npm, Python (PyPI), and APT/RPM packages.

---

## 2. How Does It Work?
1. **IAM-Controlled Repos:** Format `<region>-docker.pkg.dev/<project-id>/<repo>/<image>:<tag>`.
2. **Cleanup Policies:** Automatically delete untagged images or images older than 30 days (keep minimum N recent versions).
3. **Remote Repositories:** Cache Docker Hub / `ghcr.io` images inside GCP to avoid rate limits and speed up GKE pulls.

---

## 3. How It Is Used in Real-World Production Apps
* **Cloud Build / GitHub Actions $\rightarrow$ Artifact Registry $\rightarrow$ GKE / Cloud Run:** Enable **Immutable Image Tags** + **Cleanup Policies** + **On-Demand Vulnerability Scanning**.

---

## 4. What Is the Cost?
* **Storage:** First **0.5 GB/month FREE**, then **`$0.10/GB-month`**.
* **Same-Region Egress (to GKE / Cloud Run):** **`$0.00` (Free)**.
* **Vulnerability Scanning:** `$0.26` per container image scan (Container Analysis API).
