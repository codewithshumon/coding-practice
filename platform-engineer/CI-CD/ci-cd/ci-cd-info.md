# CI/CD (Continuous Integration & Continuous Delivery/Deployment)

## Short Summary (TL;DR)
* **What it is:** Automated software delivery practices—**CI** automatically tests, lints, scans, and builds artifacts on every commit; **CD** automatically packages and deploys those verified artifacts to `dev`, `staging`, and `prod`.
* **How it works:** Developer pushes code $\rightarrow$ CI runs unit tests, SAST, BuildKit image build (`sha-<commit>`), Trivy CVE scan, and pushes to ECR/ACR/Artifact Registry $\rightarrow$ CD (Argo CD GitOps or Helm) rolls out to Kubernetes/ECS with zero-downtime probes & rollback.
* **Real-world production use:** Eliminates "works on my machine" releases, catches bugs/vulnerabilities before production, and enables teams to deploy safely dozens of times per day.
* **Cost:** Depends on runner minutes & tooling—GitHub Actions/GitLab CI/Cloud Build have generous free tiers (`2,000–2,500 min/mo`), while self-hosted runners on Spot VMs/K8s cost only the underlying compute.

---

## 1. What Is CI/CD?
* **Continuous Integration (CI):** Every PR/commit triggers automated linting, unit/integration tests, security scans, and immutable container builds.
* **Continuous Delivery:** Releases are always ready to deploy to `prod` with 1 click (manual approval gate).
* **Continuous Deployment:** Every commit passing all gates deploys to `prod` automatically.

---

## 2. How Does It Work?
1. **Commit & PR Gate:** Lint + Unit Tests + SAST + `helm lint`.
2. **Build & Scan:** BuildKit builds multi-stage non-root image tagged `sha-<commit>`, Trivy scans for `CRITICAL`/`HIGH` CVEs, pushes to private registry.
3. **GitOps / Deploy:** Updates `values.yaml` (`[skip ci]`) so Argo CD syncs `staging`/`prod` automatically.

---

## 3. How It Is Used in Real-World Production Apps
* **Separation of CI and CD:** CI never holds `cluster-admin` kubeconfig credentials; CI only pushes images + commits tags to Git, while **Argo CD** inside Kubernetes pulls and deploys.

---

## 4. What Is the Cost?
* **Open-Source Engines (Jenkins, Argo CD):** `$0` license cost; pay only for Kubernetes/VM compute.
* **Managed SaaS (GitHub Actions, GitLab CI, CircleCI):** Free tiers (`400–2,500` min/mo), then `$0.008/min` (Linux) or `$0` orchestration fee for self-hosted runners.
