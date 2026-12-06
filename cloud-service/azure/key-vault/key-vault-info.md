# Azure Key Vault (Secrets, Keys & Certificates)

## Short Summary (TL;DR)
* **What it is:** Azure's unified **secrets, encryption keys, and TLS certificate vault** (combines the roles of **AWS Secrets Manager + AWS KMS + AWS ACM** in one service!).
* **How it works:** Stores **Secrets** (DB passwords, API keys), **Keys** (HSM-backed RSA/EC keys for CMK encryption), and **Certificates** (TLS certs with auto-renewal), accessed privately via **Private Endpoint** + **Azure RBAC** (Managed Identity / AKS CSI Driver).
* **Real-world production use:** Syncs secrets directly into AKS Pods via the **Secrets Store CSI Driver** or External Secrets Operator, supplies SSL certs to Application Gateway, and encrypts Blob Storage / Postgres with Customer-Managed Keys.
* **Cost:** Extremely cheap—**Standard secrets cost `$0.03` per 10,000 operations** (no per-secret monthly fee like AWS `$0.40`!); **RSA 2048 keys are `$1/key/month`**, and **TLS certificate renewals are `$3/request`**.

---

## 1. What Is Azure Key Vault?
**Azure Key Vault** is the central HSM-backed vault for secrets, cryptographic keys, and SSL/TLS certificates in Azure. Unlike AWS (which splits Secrets Manager, KMS, and ACM into 3 services), Key Vault handles all three.

---

## 2. How Does It Work?
1. **Authorization (Azure RBAC):** Grant `Key Vault Secrets User` (read-only) to your AKS Workload Identity or Managed Identity—never use legacy Vault Access Policies for new vaults.
2. **AKS CSI Driver:** Mounts Key Vault secrets directly into AKS Pod memory (`tmpfs`) or syncs them to Kubernetes `Secret`s automatically.
3. **Soft Delete & Purge Protection:** Enabled in prod so an accidental/malicious `delete` keeps secrets recoverable for 90 days.

---

## 3. How It Is Used in Real-World Production Apps
* **Zero-Secret GitOps:** Argo CD deploys app manifests referencing Key Vault secret names; AKS CSI Driver + Workload Identity fetches the actual values at Pod startup.
* **Production Best Practices:** Enable **Purge Protection**, disable public network access (use **Private Endpoint**), and use **Azure RBAC** instead of Access Policies.

---

## 4. What Is the Cost?
* **Secrets (Standard):** **`$0.00/secret/month` + `$0.03` per 10,000 operations** (way cheaper than AWS Secrets Manager when storing 50+ secrets!).
* **Keys (Software-protected):** `$0.03` per 10,000 operations; **HSM-protected (`Premium`):** `$1.00/key/month` + `$0.03/10k` ops.
* **Certificates:** `$3.00` per certificate renewal request.
