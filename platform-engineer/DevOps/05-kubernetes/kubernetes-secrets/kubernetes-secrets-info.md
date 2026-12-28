# Kubernetes Secrets (Encryption, Hygiene & External Sync)

## Short Summary (TL;DR)
* **What it is:** Kubernetes' native API object for injecting sensitive values (DB passwords, API tokens, TLS keypairs, registry pulls) into Pods.
* **How it works:** **CRITICAL:** Values in Secrets are only **Base64-encoded — NOT encrypted!** True protection requires **encryption-at-rest via KMS** on `etcd`, strict **RBAC**, and syncing from external secret stores.
* **Real-world production use:** **Never commit plaintext `Secret` YAML to Git**—sync dynamically from **AWS Secrets Manager / Vault** via **External Secrets Operator (ESO)** or encrypt with **SealedSecrets / SOPS**.
* **Cost:** **`$0.00` (Free — core K8s object)**; AWS KMS/Secrets Manager billed separately.

---

## 1. The #1 Kubernetes Secret Myth
`echo "cGFzc3dvcmQ=" | base64 -d` decodes any K8s Secret instantly! Treat Secrets as sensitive plaintext unless `etcd` KMS encryption + strict RBAC are active.

---

## 2. How Does It Work?
1. **Common Secret Types:** `Opaque` (app env/files), `kubernetes.io/tls` (`tls.crt` + `tls.key`), `kubernetes.io/dockerconfigjson` (registry pull creds).
2. **Injection:** Mount as read-only files (safer — avoids leaking via crash dumps/env listings) or `envFrom.secretRef`.
3. **Defense in Depth:**
   * Enable **KMS envelope encryption** on EKS/GKE `etcd`.
   * Restrict `get/list/watch` on `secrets` via **RBAC**.
   * Sync from **External Secrets Operator (ESO)** or **Vault CSI driver** (zero secrets in Git!).

---

## 3. How It Is Used in Real-World Production Apps
* **Production Standard:** App secrets live in AWS Secrets Manager / Vault → synced by ESO into K8s Secrets → mounted in Pods with RBAC lockdown.

---

## 4. What Is the Cost?
* **K8s Secret object:** **`$0.00`**.
