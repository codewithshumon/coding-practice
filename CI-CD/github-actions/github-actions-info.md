# GitHub Actions

## Short Summary (TL;DR)
* **What it is:** GitHub's native **CI/CD automation platform**—runs YAML workflows stored in `.github/workflows/*.yml` on triggers like `push`, `pull_request`, `workflow_dispatch`, or `schedule`.
* **How it works:** Workflows define `jobs` $\rightarrow$ `steps` running on **GitHub-hosted runners** (`ubuntu-latest`) or **Self-Hosted Runners** (inside your VPC/Kubernetes via ARC), authenticating to AWS/Azure/GCP via **OIDC** (zero static keys!).
* **Real-world production use:** Runs `lint-and-test`, BuildKit multi-stage Docker builds (`sha-<commit>`), Trivy CVE scans, ECR/ACR/Artifact Registry pushes, Terraform `plan`/`apply`, and GitOps `values.yaml` updates (`[skip ci]`).
* **Cost:** **Unlimited minutes for public repos**; private repos get **2,000 free Linux minutes/month** (Free plan), then `$0.008/minute`—or **`$0` GitHub orchestration fee** on self-hosted runners.

---

## 1. What Is GitHub Actions?
**GitHub Actions** turns `.github/workflows/*.yml` into event-driven CI/CD pipelines living right beside your application code.

---

## 2. How Does It Work?
1. **OIDC Federation (Zero Static Secrets):** `permissions: { id-token: write }` lets GitHub Actions request temporary 15-min AWS/Azure/GCP tokens—no `AWS_ACCESS_KEY_ID` stored in GitHub Secrets!
2. **Self-Hosted Runners (ARC):** **Actions Runner Controller** spins up ephemeral runner Pods inside EKS/AKS/GKE when jobs queue and deletes them immediately after.
3. **Concurrency & Environments:** `concurrency:` cancels stale PR runs; `environment: production` enforces manual reviewer approvals.

---

## 3. How It Is Used in Real-World Production Apps
* **Full Polyglot CI + GitOps:** `lint-and-test` $\rightarrow$ `build-scan-push` (BuildKit + Trivy) $\rightarrow$ `update-gitops` (updates `values.yaml` with `[skip ci]` so Argo CD deploys).

---

## 4. What Is the Cost?
* **Public Repos:** **`$0.00` (Free)**.
* **Private Repos (GitHub-hosted):** 2,000 min/mo Free (3,000 on Team); extra Linux = `$0.008/min` (`$0.006/min` on newer runners).
* **Self-Hosted Runners:** `$0` per-minute fee from GitHub; pay only your own VM/Kubernetes Spot compute.
