# AWS Organizations (Multi-Account Governance & SCPs)

## Short Summary (TL;DR)
* **What it is:** AWS's central **multi-account management and governance** service—lets you group separate AWS accounts (`security`, `shared-services`, `dev`, `staging`, `prod`) under one organization with consolidated billing and **Service Control Policies (SCPs)**.
* **How it works:** You organize accounts into **Organizational Units (OUs)** (`Security`, `Workloads/Prod`, `Workloads/NonProd`), attach **SCPs** (guardrails that even `AdministratorAccess` in a child account cannot bypass), and manage human access centrally via **IAM Identity Center (SSO)**.
* **Real-world production use:** Prevents a `dev` mistake or compromised `staging` key from touching `prod` databases/S3, centralizes CloudTrail/GuardDuty in a locked `Security` account, and pools volume discounts across all accounts.
* **Cost:** **`$0.00` (100% Free!)** — Consolidated billing, OUs, and SCPs have zero charge.

---

## 1. What Is AWS Organizations?
In real-world enterprise AWS, you **never** run `dev`, `staging`, and `prod` in the same AWS account. **AWS Organizations** is the standard foundation ("Landing Zone" / **AWS Control Tower**) for isolating environments by AWS account.

---

## 2. How Does It Work?
1. **Management Account:** Root billing/governance account (runs **no** app workloads!).
2. **Core Accounts:**
   * `Security / Log-Archive`: Immutable CloudTrail + GuardDuty + Config logs.
   * `Shared-Services`: Central ECR, Jenkins/Argo CD, Transit Gateway, Route 53.
   * `Dev` / `Staging` / `Prod`: Isolated workload accounts (different blast radius & AWS service quotas).
3. **SCPs (Service Control Policies):** Organization-wide guardrails—for example:
   * Deny disabling CloudTrail or GuardDuty.
   * Deny creating resources outside `us-east-1` and `eu-west-1` (stops crypto-miners from spinning up GPUs in 15 regions).
   * Deny making S3 buckets public.

---

## 3. How It Is Used in Real-World Production Apps
* **Blast Radius Isolation:** If an engineer accidentally runs `terraform destroy` in `dev`, `prod` is in a completely separate AWS account and cannot be touched.
* **Consolidated Billing:** Combines S3/EC2/Data Transfer usage across all accounts to hit higher AWS volume discount tiers and share Savings Plans automatically.

---

## 4. What Is the Cost?
* **AWS Organizations & SCPs:** **`$0.00` (Free)**.
* **AWS Control Tower** (automated Landing Zone wrapper): Free itself (you only pay for the underlying CloudTrail/Config/S3 resources it creates).
