# Azure Container Registry (ACR)

## Short Summary (TL;DR)
* **What it is:** Azure's private, managed **OCI/Docker container image & Helm chart registry** (the Azure equivalent of **AWS ECR**).
* **How it works:** CI/CD authenticates via Entra ID / Managed Identity (`az acr login` or OIDC), pushes `sha-<commit>` images to `<name>.azurecr.io`, and **AKS** pulls them seamlessly using `AcrPull` RBAC—with optional **Geo-Replication** and **Private Link**.
* **Real-world production use:** Stores immutable production images for AKS and Azure Container Apps, runs **ACR Tasks** (cloud-native BuildKit builds), and replicates images across regions for multi-region DR.
* **Cost:** Fixed daily/monthly tiers—**Basic: `~$5/mo`** (10 GB), **Standard: `~$20/mo`** (100 GB), **Premium: `~$50/mo`** (500 GB + Private Link + Geo-Replication + Content Trust).

---

## 1. What Is ACR?
**Azure Container Registry (ACR)** stores Docker/OCI images and Helm charts privately in Azure. Unlike AWS ECR (pure pay-per-GB), ACR uses predictable flat-tier pricing (`Basic`, `Standard`, `Premium`).

---

## 2. How Does It Work?
1. **RBAC Integration:** Attach ACR to AKS (`az aks update --attach-acr <acr>`) so AKS worker nodes get `AcrPull` permissions automatically without `imagePullSecrets`.
2. **Geo-Replication (Premium):** Push an image once to `eastus` and ACR automatically syncs it to `westeurope` for fast local pulls.
3. **Retention & Quarantine:** Purge old untagged manifests automatically via `acr purge` tasks.

---

## 3. How It Is Used in Real-World Production Apps
* **Production Standard:** Use **Premium** tier in production so you get **Private Endpoint (Private Link)** (no public registry access) and **Geo-Replication**.
* **Production Best Practices:** Disable the legacy **Admin User** (`admin_enabled = false`)—always use Entra ID / Managed Identities.

---

## 4. What Is the Cost?
* **Basic:** `~$5/month` (10 GB included—dev/learning only).
* **Standard:** `~$20/month` (100 GB included).
* **Premium:** `~$50/month` (500 GB included + Private Link + Geo-replication; extra storage is `$0.10/GB-month`).
