# Cloud Compliance & Governance (`SOC 2`, `ISO 27001`, `PCI-DSS` & `CIS Benchmarks`)

## Short Summary (TL;DR)
* **What it is:** Industry security frameworks and technical baselines (**SOC 2**, **ISO 27001**, **PCI-DSS**, **HIPAA**, and **CIS Benchmarks**) that enterprise B2B customers and regulators require before trusting your platform with their data.
* **How it works:** Translates compliance controls into **automated infrastructure guardrails**—PR reviews + branch protection (Change Management), immutable CloudTrail + S3 Object Lock (Auditability), KMS encryption + Secrets Manager rotation (Data Protection), and **CIS Benchmark scanners** (`AWS Security Hub`, `Kubescape`, `Trivy`).
* **Real-world production use:** Enables SaaS companies to close enterprise contracts by proving automated compliance continuously via **Vanta / Drata / AWS Config / Security Hub** instead of scrambling with manual screenshots once a year.
* **Cost:** **CIS Benchmark tools (`Trivy`, `Kubescape`, `kube-bench`, `Checkov`) are `$0.00` (Free & Open Source)**; **AWS Config / Security Hub** cost pennies per resource check; **Vanta / Drata** SaaS + external SOC 2 audit typically cost `$10k–$30k+/year`.

---

## 1. How DevOps Automates Compliance Controls
* **Change Management (SOC 2 CC8.1):** Protected `main` branch + required PR approval + CI logs + Argo CD Git history = automatic audit proof of every production change!
* **Access Control (CC6.1):** SSO + MFA + quarterly access reviews + least-privilege IAM/RBAC + `selfHeal: true` preventing unapproved prod changes.
* **CIS Benchmarks:** Run `kube-bench` (Kubernetes CIS), `trivy` (IaC/Container CIS), and **AWS Security Hub (FSBP + CIS)** continuously.
* **Backup & DR Evidence:** Automated AWS Backup Vault Lock + documented quarterly restore drill logs.
