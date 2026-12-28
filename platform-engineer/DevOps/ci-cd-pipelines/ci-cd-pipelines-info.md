# CI/CD Pipelines (Stages, Artifacts, Deployment Strategies & Security)

## Short Summary (TL;DR)
* **What it is:** Automated **Continuous Integration & Continuous Delivery/Deployment** pipelines that build, lint, test, scan, package, and deploy code safely on every commit or pull request.
* **How it works:** Commits trigger **pipelines** organized into **build stages** executed on **runners/agents**. Stages cache dependencies, run **linting** and **automated tests**, produce immutable **artifacts** (tagged with semantic **versioning** / **release tags**), inject **secrets** securely, gate production with **environments & approvals**, and deploy via **rolling**, **blue/green**, or **canary** strategies with instant **rollbacks**.
* **Real-world production use:** Standardized release flow from PR validation → `staging` deploy → manual approval → `prod` progressive rollout with automated rollback on error spikes.
* **Cost:** Core concepts and open-source tooling are **`$0.00` (Free)**; hosted runner minutes vary by platform (GitHub Actions, GitLab CI, etc.).

---

## 1. What Are CI/CD Pipelines?
CI/CD replaces manual, error-prone deployments with repeatable, auditable automation so teams can ship smaller changes faster with lower risk.

---

## 2. How Does It Work?
1. **CI Stages:** Checkout → **Dependency caching** → **Linting** & static analysis → **Automated tests** (unit/integration) → Build immutable **artifacts** (Docker images, binaries, packages) → Tag with **versioning / release tags** (`semver`, `sha-<commit>`).
2. **Runners & Environments:** Ephemeral **runners/agents** execute jobs inside isolated containers across **environments** (`dev`, `staging`, `prod`) protected by **manual approvals** and branch protections.
3. **Secrets & Pipeline Security:** Never hardcode credentials—inject **secrets in CI** via masked variables or OIDC short-lived tokens. Enforce least-privilege permissions, pin action/plugin versions, and run SAST/SCA/container scans.
4. **Deployment Strategies & Rollbacks:**
   * **Blue/Green Deploys:** Run new version alongside old, switch traffic at LB, keep old ready for instant rollback.
   * **Canary Releases:** Route a small % (e.g., 5% → 25% → 100%) to the new version while monitoring error rates and latency.
   * **Rollbacks:** Revert traffic or redeploy the previous immutable artifact/image tag immediately on failure.

---

## 3. How It Is Used in Real-World Production Apps
* **PR → Merge → Deploy:** Fast PR checks block broken code; merges publish versioned images and trigger automated staging deploys followed by gated production rollouts.

---

## 4. What Is the Cost?
* **Self-hosted runners & OSS tools:** Infrastructure compute cost only.
* **Managed SaaS CI minutes:** Free tiers included; paid overages per compute minute.
