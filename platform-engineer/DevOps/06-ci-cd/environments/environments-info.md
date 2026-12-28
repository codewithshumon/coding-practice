# CI/CD Environments (`dev`, `staging`, `prod` & Isolation)

## Short Summary (TL;DR)
* **What it is:** Dedicated deployment targets (**`dev`**, **`staging`**, **`prod`**, plus ephemeral **PR preview envs**) that let teams test safely before exposing changes to real customers.
* **How it works:** Each environment has its own scoped config, secrets, URLs, cloud accounts/clusters, protection rules, and deployment audit history.
* **Real-world production use:** Automatic deploys to `dev`/`staging` on merge, ephemeral preview envs per PR, and strictly isolated `prod` AWS accounts/clusters requiring approvals and passing smoke tests.
* **Cost:** **CI environment features are free**; cloud cost scales with how many non-prod environments stay running (auto-stop non-prod at night!).

---

## 1. Why Separate Environments Matter
Testing directly in production—or sharing one database between `staging` and `prod`—turns minor migration typos into catastrophic outages.

---

## 2. How Does It Work?
1. **Parity Without Waste:** Keep `staging` **structurally identical** to `prod` (same Terraform modules, K8s manifests, engine versions) with **smaller instance sizes / fewer replicas**—never share IAM roles, VPCs, or DBs!
2. **Protection Rules:**
   * `dev` / PR previews: unrestricted, auto-deploy, auto-destroy on PR close.
   * `staging`: auto-deploy from `main`, runs integration/E2E suite.
   * `prod`: protected branch only, required reviewers, deploy freeze windows.
3. **GitOps Layout:** Separate overlays (`envs/dev`, `envs/staging`, `envs/prod`) with Kustomize or Helm values files.

---

## 3. How It Is Used in Real-World Production Apps
* **Account-Level Isolation:** Best practice on AWS is **separate AWS Accounts** (`org-dev`, `org-staging`, `org-prod`) under AWS Organizations—impossible to accidentally delete prod while testing dev!

---

## 4. What Is the Cost?
* **Save 60%+:** Schedule non-prod EC2/RDS/EKS nodes to stop outside working hours (or use lightweight ephemeral preview namespaces).
