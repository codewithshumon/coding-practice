# CI/CD Artifacts (Immutable Build Outputs & Retention)

## Short Summary (TL;DR)
* **What it is:** The compiled, packaged, or generated outputs produced by a CI build—**Docker images, binaries, JARs, wheels, frontend `dist/` bundles, SBOMs, coverage reports, or Terraform `.tfplan` files**.
* **How it works:** Built once, stored in a versioned **artifact repository** (ECR/GHCR, S3, Nexus, Artifactory, or CI run artifacts), checksummed/signed, and downloaded unchanged by test/deploy stages.
* **Real-world production use:** Guaranteeing **bit-for-bit identical promotion** (`staging` → `prod`), attaching test reports/plans to PRs, and enabling instant rollbacks by redeploying a previous artifact.
* **Cost:** **GitHub/GitLab free storage quotas included**; S3/ECR storage ~$0.023–$0.10/GB-month.

---

## 1. Build Once, Deploy Everywhere
Rebuilding source code separately for `staging` and `prod` invites subtle dependency drift (a new npm patch breaks `prod` even though `staging` passed!). Artifacts eliminate that risk.

---

## 2. How Does It Work?
1. **Short-Lived vs Release Artifacts:**
   * **Workflow artifacts** (`upload-artifact` — `dist/`, coverage, `tfplan`): expire in 7–30 days to stay free/cheap.
   * **Release registries** (ECR, npm, PyPI, S3): versioned permanently/per retention policy with immutable tags & SHA-256 digests.
2. **Security:** Sign production artifacts (Sigstore/Cosign) and enforce retention cleanup rules to control storage bills.

---

## 3. How It Is Used in Real-World Production Apps
* **Terraform Plan Artifact:** Save `terraform plan -out=tfplan` in CI, review exact diff, then apply that *exact* binary plan file on merge (zero surprise drift!).

---

## 4. What Is the Cost?
* **S3:** `$0.023/GB-mo`; **ECR:** `$0.10/GB-mo`.
