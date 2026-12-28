# External Secrets Operator (ESO)

## Short Summary (TL;DR)
* **What it is:** A CNCF Kubernetes operator that **syncs secrets from external cloud vaults** (**AWS Secrets Manager**, **Azure Key Vault**, **GCP Secret Manager**, **HashiCorp Vault**) into native Kubernetes `Secret` objects automatically.
* **How it works:** You commit an `ExternalSecret` YAML (which contains **only** the secret key name/path—**zero** actual passwords!) to Git; Argo CD deploys it, and ESO uses **IRSA / Workload Identity** to fetch the real secret values from the cloud vault and keep Kubernetes `Secret`s in sync.
* **Real-world production use:** Solves the biggest GitOps problem (*"How do I store DB passwords and API keys safely if Argo CD deploys everything from Git?"*).
* **Cost:** **External Secrets Operator itself is `$0.00` (Free & Open Source)**; pay only your cloud vault's tiny API/secret fee (e.g., AWS `$0.40/secret/mo`, GCP `$0.06/version/mo`, Azure `$0.03/10k` ops).

---

## 1. What Is External Secrets Operator?
You can **never** commit plaintext `DB_PASSWORD` or `JWT_SECRET` in Git. **ESO** bridges GitOps (Argo CD) and cloud secret vaults cleanly.

---

## 2. How Does It Work?
1. **`SecretStore` / `ClusterSecretStore`:** Connects to AWS Secrets Manager, Azure Key Vault, or GCP Secret Manager using passwordless IRSA / Workload Identity.
2. **`ExternalSecret`:** Maps `remoteRef.key: prod/voiceseek/db` $\rightarrow$ Kubernetes `Secret` `voiceseek-db-secret` (refreshed every `1h`).

---

## 3. How It Is Used in Real-World Production Apps
* **Zero-Secret GitOps:** Every production EKS/AKS/GKE cluster running Argo CD pairs it with **ESO** (or Sealed Secrets) so Git stays 100% secret-free.

---

## 4. What Is the Cost?
* **External Secrets Operator:** **`$0.00` (Free & Open Source)**.
