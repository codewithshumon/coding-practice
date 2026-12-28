# Container Registries (ECR, GHCR, Docker Hub & Harbor)

## Short Summary (TL;DR)
* **What it is:** Secure storage and distribution servers that host versioned **OCI container images** (layers + manifests) so CI pushes them and clusters pull them.
* **How it works:** Authenticate (`docker login`), tag with registry path (`<registry>/<org>/<app>:<tag>`), `docker push`, and configure clusters to pull privately using IAM/tokens.
* **Real-world production use:** **AWS ECR**, **GHCR**, **GCR/Artifact Registry**, **ACR**, or self-hosted **Harbor**—with image scanning, lifecycle cleanup policies, and immutable tags enabled.
* **Cost:** **GHCR public is `$0.00`**; **AWS ECR costs `$0.10/GB-month`** (500 MB free tier/mo for 12 mo); Docker Hub free allows limited pulls/1 private repo.

---

## 1. What Are Container Registries?
Registries decouple *building* images (in CI) from *running* them (in EKS/ECS/VMs), providing auth, vulnerability scanning, replication, and audit logs.

---

## 2. How Does It Work?
1. **Popular Registries:** **AWS ECR** (native IAM, zero egress inside same-region VPC), **GHCR** (tight GitHub Actions integration), **Artifact Registry** (GCP), **Harbor** (open-source self-hosted with signing/RBAC), **Docker Hub** (public base images — watch pull rate limits!).
2. **Pull-Through Cache:** Mirror Docker Hub images inside ECR/Harbor to avoid `429 Too Many Requests` rate limits and outages.
3. **Lifecycle Policies:** Auto-expire untagged/old PR images after 7–30 days to keep storage bills tiny.

---

## 3. How It Is Used in Real-World Production Apps
* **Tag Immutability + Same Region:** Enable immutable tags in ECR so no one can silently overwrite `v1.4.2`, and keep registry in the same region as compute for fast pulls and zero egress fees.

---

## 4. What Is the Cost?
* **AWS ECR:** `$0.10/GB-month` (+ free same-region pulls).
* **Harbor (OSS):** **`$0.00`** (+ storage/VM).
