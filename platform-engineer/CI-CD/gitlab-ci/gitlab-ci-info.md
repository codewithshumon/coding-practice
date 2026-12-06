# GitLab CI/CD

## Short Summary (TL;DR)
* **What it is:** GitLab's built-in **CI/CD engine** configured via a single `.gitlab-ci.yml` file at the repository root—tightly integrated with GitLab Container Registry, Environments, and Security Scanning.
* **How it works:** Pipelines run sequential `stages` (`test`, `build`, `scan`, `deploy`) executed by **GitLab Runners** (Docker, Kubernetes executor, or SaaS runners), with DAG (`needs:`) parallelization, caching, and **OIDC (`id_tokens`)** cloud auth.
* **Real-world production use:** All-in-one DevSecOps platform used heavily by enterprises running self-hosted GitLab or GitLab.com—builds with Kaniko/BuildKit, scans with Trivy/GitLab SAST, and deploys to EKS/GKE or triggers Argo CD.
* **Cost:** **GitLab.com Free tier includes 400 compute minutes/month** (5 users); **Premium is `$29/user/month`** (10,000 mins); **Self-Hosted GitLab CE + Kubernetes Runners are `$0` license cost**.

---

## 1. What Is GitLab CI/CD?
**GitLab CI/CD** is famous for its clean `stages` + `needs:` DAG pipeline model, built-in **Container Registry**, **Environment** deployment tracking, and **Review Apps** (ephemeral preview environments per Merge Request).

---

## 2. How Does It Work?
1. **`.gitlab-ci.yml`:** Defines `stages`, `rules:` (when to run), `artifacts:` (pass build outputs), and `environment:` (track what's live in `staging`/`prod`).
2. **Kubernetes Executor:** GitLab Runner inside EKS/GKE spins up a temporary Pod per job and deletes it afterward.

---

## 3. How It Is Used in Real-World Production Apps
* **Enterprise Self-Hosted DevSecOps:** Banks and regulated companies run GitLab on-prem/private VPC with Kubernetes Runners, OIDC to AWS/GCP, and `when: manual` production gates.

---

## 4. What Is the Cost?
* **GitLab CE (Self-Hosted) + Own Runners:** **`$0` license cost**.
* **GitLab.com SaaS:** Free (`400` compute min/mo), Premium (`$29/user/mo`, `10,000` min/mo), Ultimate (`$99/user/mo`, full compliance/security dashboards).
