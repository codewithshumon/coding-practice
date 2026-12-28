# AWS IAM (Identity and Access Management, Roles & OIDC)

## Short Summary (TL;DR)
* **What it is:** AWS's centralized authentication & authorization service controlling **who (users, SSO, roles, workloads)** can call **which AWS API actions** on **which resources**.
* **How it works:** Evaluates JSON policies (**deny by default**; any **explicit `Deny` always wins** over `Allow`). **IAM Roles** issue short-lived temporary STS tokens—eliminating static access keys.
* **Real-world production use:** Locking down the root account with MFA, human access via **IAM Identity Center (SSO)**, EC2/ECS/EKS access via **Roles / Pod Identity**, and GitHub Actions via **OIDC**.
* **Cost:** **`$0.00` (Free — built into AWS)**.

---

## 1. What Is AWS IAM?
IAM is the security perimeter of AWS—every API call (`s3:GetObject`, `ec2:RunInstances`) passes through IAM policy evaluation first.

---

## 2. How Does It Work?
1. **Policy Evaluation Order:** Explicit `Deny` → SCP (Organizations) → Permissions Boundary / Resource Policy → Identity Policy `Allow` → Default Implicit `Deny`.
2. **Roles Over Static Keys:** Attach Instance Profiles to EC2, Task Roles to ECS, IRSA / **EKS Pod Identity** to K8s ServiceAccounts, and OIDC trust policies to CI/CD.
3. **Least Privilege:** Scope `Action:` and `Resource:` ARNs tightly (avoid `*` admin policies), enforce MFA everywhere, and audit unused permissions with **IAM Access Analyzer** + **CloudTrail**.

---

## 3. How It Is Used in Real-World Production Apps
* **Zero Access Keys Rule:** Never create IAM Users with long-lived `AKIA...` keys for CI or apps—always assume short-lived IAM Roles via STS.

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
