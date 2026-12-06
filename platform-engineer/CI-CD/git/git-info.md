# Git (Version Control & Branching Workflows)

## Short Summary (TL;DR)
* **What it is:** The distributed **version control system** that tracks every code, Dockerfile, Helm chart, and Terraform change—and serves as the **single source of truth** in GitOps.
* **How it works:** Stores snapshots (commits) in a local `.git` repository synced with remotes (GitHub/GitLab) using branches, Pull Requests (PRs), tags, and hooks.
* **Real-world production use:** **Trunk-Based Development** (short-lived feature branches $\rightarrow$ PR with required CI checks + code review $\rightarrow$ squash-merge to `main` $\rightarrow$ tagged releases `v1.2.3`).
* **Cost:** **`$0.00` (100% Free & Open Source)**; GitHub/GitLab/Bitbucket offer free unlimited private repositories.

---

## 1. What Is Git?
**Git** is the industry-standard distributed VCS. Every engineer has a full copy of the repository history locally, enabling fast branching, offline commits, and cryptographic SHA-1/SHA-256 commit integrity.

---

## 2. How Does It Work?
1. **Working Tree $\rightarrow$ Staging (`git add`) $\rightarrow$ Commit (`git commit`) $\rightarrow$ Remote (`git push`).**
2. **Branch Protection (`main`):** Blocks direct `git push --force` or unreviewed commits; requires passing CI checks + 1–2 approvals before merge.
3. **Commit SHA Traceability:** CI tags Docker images with `sha-<short-sha>` so any running Pod in `prod` maps back to the exact Git commit.

---

## 3. How It Is Used in Real-World Production Apps
* **Trunk-Based Development + GitOps:** Short-lived branches (`feat/auth`, `fix/timeout`) merge to `main` via PR; `[skip ci]` commits from CI update Helm `values.yaml` without infinite loops.
* **Production Best Practices:** Never commit `.env`, private `.key`/`.pem` files, or `terraform.tfstate` (use `.gitignore` + pre-commit secret scanning like `gitleaks`).

---

## 4. What Is the Cost?
* **Git CLI:** **`$0.00` (Free)**.
* **GitHub / GitLab Hosting:** Free for individuals & small teams; GitHub Team `$4/user/mo`, Enterprise `$21/user/mo`.
