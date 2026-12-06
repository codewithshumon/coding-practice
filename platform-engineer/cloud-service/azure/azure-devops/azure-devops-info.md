# Azure DevOps (Pipelines, Repos & Artifacts)

## Short Summary (TL;DR)
* **What it is:** Microsoft's all-in-one CI/CD and software delivery suite—includes **Azure Repos** (Git), **Azure Pipelines** (YAML CI/CD), **Azure Boards** (Agile/Scrum), **Azure Artifacts** (npm/PyPI/NuGet), and **Azure Test Plans**.
* **How it works:** Commits/PRs in Azure Repos or GitHub trigger `azure-pipelines.yml` workflows on Microsoft-hosted or **Self-Hosted Agents** (in your private VNet/AKS) to build/scan containers, push to ACR, and deploy via Helm/Terraform/Argo CD.
* **Real-world production use:** Enterprise CI/CD with multi-stage YAML pipelines (`Build` $\rightarrow$ `Scan` $\rightarrow$ `Dev` $\rightarrow$ **Manual Approval Gate** $\rightarrow$ `Prod`), OIDC Workload Identity Federation to Azure, and Variable Groups linked to Azure Key Vault.
* **Cost:** **Free for up to 5 users** (unlimited private Git repos) + **1 free Microsoft-hosted CI job (1,800 min/mo)** + **1 free self-hosted job**; extra parallel jobs cost **`$40/month`** (Microsoft-hosted) or **`$15/month`** (self-hosted).

---

## 1. What Is Azure DevOps?
**Azure DevOps** is Microsoft's enterprise alternative to GitHub Actions + Jira + Artifactory combined. While many teams use GitHub + GitHub Actions today, **Azure Pipelines** remains deeply entrenched in enterprise `.NET`, AKS, and regulated environments.

---

## 2. How Does It Work?
1. **YAML Pipelines (`azure-pipelines.yml`):** Multi-stage pipelines (`stages` $\rightarrow$ `jobs` $\rightarrow$ `steps`) stored in Git.
2. **Service Connections (Workload Identity Federation):** Uses **OIDC** to authenticate to Azure subscriptions and ACR without expiring client secrets.
3. **Environments & Approval Gates:** `prod` environment pauses deployment until a Senior DevOps/Tech Lead clicks **Approve** in the UI.
4. **Agents:** Microsoft-hosted (fresh ephemeral VM per run) or **Self-Hosted VMSS / AKS Agents** (can reach private AKS clusters and private ACR).

---

## 3. How It Is Used in Real-World Production Apps
* **CI/CD + GitOps:** Azure Pipelines builds Docker images with BuildKit, scans with Trivy, pushes to ACR, and updates `values-prod.yaml` in Git for Argo CD—or runs `terraform plan` / `apply` with manual approval.
* **Key Vault Integration:** Variable Groups automatically pull secrets from Azure Key Vault and mask them in pipeline logs.

---

## 4. What Is the Cost?
* **Users (Basic Plan):** First **5 users FREE**, then **`$6/user/month`**.
* **Microsoft-Hosted Parallel Jobs:** 1 free (1,800 mins/mo); extra unlimited parallel jobs = **`$40/month`** each.
* **Self-Hosted Parallel Jobs:** 1 free; extra = **`$15/month`** each.
* **Azure Artifacts:** First **2 GB free**, then `$2/GB-month`.
