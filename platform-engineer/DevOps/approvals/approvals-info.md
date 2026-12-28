# CI/CD Approvals (Manual Gates, Branch Protection & Change Control)

## Short Summary (TL;DR)
* **What it is:** Automated or human sign-off gates inside CI/CD pipelines ensuring risky changes (especially `production` deploys or destructive Terraform applies) are reviewed before execution.
* **How it works:** Combine **PR branch protection** (required reviews + green status checks + CODEOWNERS) with **Environment deployment approvals** (wait timer / required reviewer before `prod` job starts).
* **Real-world production use:** Satisfying SOC 2/ISO 27001 separation-of-duties audits, requiring SRE approval on `terraform apply` to prod, and pausing promotions until staging QA verifies.
* **Cost:** **Included in GitHub/GitLab** (some private-repo environment reviewer gates require Team/Pro plans).

---

## 1. Approvals Without Creating Bottlenecks
Too many slow approval boards push teams into risky giant monthly releases. Automate low-risk verification (tests/scans/canaries) and reserve human approvals for **PR peer review + high-blast-radius changes**.

---

## 2. How Does It Work?
1. **PR Protection Rules:** Block direct pushes to `main`; require 1–2 approvals (via `CODEOWNERS` for infra/IAM/payments), passing CI checks, and signed commits if needed.
2. **Pipeline Environment Gates:** Pause the `deploy-prod` job until an authorized reviewer approves the diff/release notes (with `wait timer` or Slack notification).
3. **Separation of Duties:** Prevent the PR author from self-approving production changes in regulated fintech/healthcare apps.

---

## 3. How It Is Used in Real-World Production Apps
* **GitOps Approval Flow:** Approving & merging a PR to the `prod` GitOps repo *is* the audited production approval—Argo CD automatically syncs immediately after merge.

---

## 4. What Is the Cost?
* **Free on public repos**; private repo environment protection gates vary by vendor tier.
