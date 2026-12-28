# CI/CD Pipelines (Flow, Design & Fast Feedback Loops)

## Short Summary (TL;DR)
* **What it is:** An automated, version-controlled sequence of stages (**build → test → scan → package → deploy → verify**) triggered on every Git push, PR, or release tag.
* **How it works:** Defined as code (`.github/workflows/`, `.gitlab-ci.yml`, `Jenkinsfile`) so every code change passes repeatable quality and security gates before reaching users.
* **Real-world production use:** Keeping PR feedback under 5–10 minutes via parallel jobs and caching, deploying continuously to `staging`, and gating `prod` with approvals and progressive rollouts.
* **Cost:** **Pipeline-as-code is `$0.00`**; hosted CI compute minutes vary per vendor.

---

## 1. What Makes a Great Pipeline?
A good pipeline is **fast, deterministic, fail-fast, and secure**—developers trust a green check means safe to ship, and a red check explains why immediately.

---

## 2. How Does It Work?
1. **Standard Flow:** Lint/Format (30s) → Unit Tests & SAST (2m) → Build Immutable Artifact/Image & Scan (3m) → Deploy Staging + Smoke/E2E Tests → Approve → Deploy Prod (Canary/Blue-Green) → Verify Metrics.
2. **Fail Fast + Parallelism:** Run cheap checks (lint, typecheck, secret scan) in parallel with fast unit tests so bad PRs fail in seconds before expensive Docker builds run.
3. **Immutable Promotion:** **Build once, deploy everywhere**—promote the exact tested artifact SHA across `dev → staging → prod` (never rebuild separately for `prod`!).

---

## 3. How It Is Used in Real-World Production Apps
* **Reusable Org Templates:** Maintain centralized workflow templates across microservices so every repo inherits scans, caching, and deploy standards automatically.

---

## 4. What Is the Cost?
* **Varies by platform:** Free tiers included on GitHub/GitLab; self-hosted runners pay VM/cluster cost only.
