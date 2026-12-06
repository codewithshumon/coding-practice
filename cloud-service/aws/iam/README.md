# AWS IAM (Identity and Access Management)

## Short Summary (TL;DR)
* **What it is:** AWS's centralized **authentication (who you are)** and **authorization (what you are allowed to do)** service—controls every API call across your entire AWS account.
* **How it works:** You define JSON **Policies** (`Allow`/`Deny` on `Action` + `Resource` + `Condition`) and attach them to **Users**, **Groups**, or **Roles**; every AWS API request is evaluated against all applicable policies (explicit `Deny` always wins).
* **Real-world production use:** **IAM Roles** for EKS Pods (IRSA / Pod Identity), EC2 Instance Profiles, **OIDC Federation** for GitHub Actions (zero long-lived AWS keys!), and **AWS IAM Identity Center (SSO)** for human engineers.
* **Cost:** **`$0` — completely free!** AWS does not charge anything for IAM users, groups, roles, policies, or Identity Center SSO. *(Only external security tools like AWS KMS keys or CloudTrail S3 storage have small costs.)*

---

## 1. What Is IAM?
**AWS Identity and Access Management (IAM)** is the security backbone of AWS. Every single action—launching an EC2 instance, reading an S3 file, deploying to EKS, or pulling an ECR image—is an AWS API call checked by IAM.

Core building blocks:
* **IAM Policy:** A JSON document stating `Effect` (`Allow` or `Deny`), `Action` (e.g., `s3:GetObject`), `Resource` (e.g., `arn:aws:s3:::my-bucket/*`), and optional `Condition` (e.g., `aws:RequestedRegion == "us-east-1"`).
* **IAM Role:** A temporary identity with **no permanent password or access keys**—assumed by AWS services (EC2, EKS Pods, Lambda) or external CI/CD (GitHub Actions via OIDC) to get short-lived STS tokens.
* **IAM User & Group:** Long-lived human/machine identities (discouraged in modern production in favor of SSO + Roles).

---

## 2. How Does It Work?
1. **Authentication:** A human signs in via SSO (or a Pod/GitHub workflow calls `sts:AssumeRoleWithWebIdentity`).
2. **Temporary Credentials (STS):** AWS Security Token Service (STS) issues short-lived credentials (`AccessKeyId`, `SecretAccessKey`, `SessionToken`) valid for 15 minutes to 12 hours.
3. **Policy Evaluation Order:**
   1. Default is **Implicit Deny** (nothing is allowed unless explicitly permitted).
   2. Check SCPs (AWS Organizations Service Control Policies) + Resource Policies + Identity Policies.
   3. If **any** policy has an **Explicit `Deny`** $\rightarrow$ **DENIED** (always wins).
   4. Otherwise, if there is an **Explicit `Allow`** $\rightarrow$ **ALLOWED**.

---

## 3. How It Is Used in Real-World Production Apps
* **GitHub Actions OIDC (No Static Keys):** GitHub Actions presents a signed OIDC JWT to AWS STS and assumes an IAM Role (`deploy-prod-role`) to push to ECR—zero `AWS_ACCESS_KEY_ID` secrets stored in GitHub!
* **EKS IRSA / Pod Identity:** `node-api` Pod uses a Kubernetes `ServiceAccount` linked to an IAM Role that can *only* read 1 S3 bucket and 1 Secrets Manager secret—other Pods on the same EC2 node get zero access.
* **AWS Organizations + SCPs:** Root organization blocks anyone (even `AdministratorAccess` in a child account) from disabling CloudTrail or creating resources outside approved regions.
* **Production Best Practices:**
  * **Lock away the AWS Root User** with hardware MFA and **never** use it for daily work.
  * Follow **Least Privilege** (never attach `AdministratorAccess` or `s3:*` on `*` to application roles).
  * Ban long-lived IAM User `AKIA...` access keys—use **IAM Identity Center (SSO)** for humans and **IAM Roles + OIDC** for workloads/CI.

---

## 4. What Is the Cost?
* **IAM (Users, Groups, Roles, Policies, OIDC, STS): `$0.00` (100% Free).**
* **AWS IAM Identity Center (SSO): `$0.00` (100% Free).**
* **Related security services (separate billing):**
  * **AWS KMS** (custom encryption keys used in IAM policies): `$1/month` per customer-managed key + `$0.03` per 10,000 API calls.
  * **IAM Access Analyzer:** Basic unused/external-access findings are **free**; paid **Unused Access** monitoring is `$0.20` per analyzed IAM role/user per month.
