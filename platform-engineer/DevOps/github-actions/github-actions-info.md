# GitHub Actions (Event-Driven CI/CD Automation)

## Short Summary (TL;DR)
* **What it is:** GitHub's native **CI/CD and workflow automation** platform built directly into repositories using YAML files under `.github/workflows/`.
* **How it works:** Git events (`push`, `pull_request`, `workflow_dispatch`, `schedule`) trigger **workflows** containing **jobs** and **steps** that run on GitHub-hosted or self-hosted **runners**, reusing community/custom **actions**.
* **Real-world production use:** Running PR checks (lint, test, Docker build, Trivy scan), publishing images to GHCR/ECR, and deploying to AWS/K8s via **OIDC** without long-lived AWS keys.
* **Cost:** **Free for public repos**; private repos include **2,000 free Linux minutes/month**, then ~$0.008/min (Linux).

---

## 1. What Is GitHub Actions?
GitHub Actions keeps CI/CD definitions versioned right next to application code, tightly integrated with PR checks, environments, approvals, and security alerts.

---

## 2. How Does It Work?
1. **Workflow Structure:** `on:` triggers → `jobs:` (parallel by default, ordered with `needs:`) → `steps:` (`uses:` actions or `run:` shell commands).
2. **Caching & Artifacts:** Use `actions/cache` for npm/pip/go/Docker layers and `actions/upload-artifact` to share build outputs across jobs.
3. **Secrets & Environments:** Configure `secrets.*`, `vars.*`, and GitHub **Environments** with required reviewers for production approvals.
4. **Security Best Practices:** Pin third-party actions to full commit SHAs, set minimal `permissions:`, and use **OIDC federation** for cloud deployments.

---

## 3. How It Is Used in Real-World Production Apps
* **Reusable Workflows:** Centralize org-wide CI/CD templates (`workflow_call`) so 20+ microservices share one maintained build/scan/deploy pipeline.

---

## 4. What Is the Cost?
* **Public repos:** **`$0.00` (Unlimited)**.
* **Private repos:** 2,000–50,000 free minutes/mo depending on plan; paid per minute thereafter.
