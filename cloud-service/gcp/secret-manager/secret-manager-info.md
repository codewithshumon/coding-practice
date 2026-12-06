# Google Cloud Secret Manager

## Short Summary (TL;DR)
* **What it is:** GCP's encrypted, versioned vault for storing sensitive configuration—DB passwords, API keys, JWT secrets, and TLS certs (the GCP equivalent of **AWS Secrets Manager** / **Azure Key Vault**).
* **How it works:** Secrets are stored as immutable **Versions** (`latest`, `1`, `2`), encrypted at rest, audited in Cloud Audit Logs, and mounted directly into **Cloud Run** (as env vars/files) or **GKE** (via **External Secrets Operator** + Workload Identity).
* **Real-world production use:** Eliminates `.env` files and plaintext Kubernetes `Secret`s from Git; supports automatic secret rotation notifications via **Pub/Sub** + Cloud Run Functions.
* **Cost:** **6 active secret versions + 10,000 access operations/month FREE**; after that **`$0.06` per active secret version/month** + **`$0.03` per 10,000 access operations** (way cheaper than AWS's `$0.40/secret/mo`!).

---

## 1. What Is Cloud Secret Manager?
**Secret Manager** is GCP's central vault for sensitive data, offering fine-grained per-secret IAM permissions (`roles/secretmanager.secretAccessor`) and regional or automatic global replication.

---

## 2. How Does It Work?
1. **Versions & Rollbacks:** Updating a secret creates version `2` without overwriting version `1`, making rollbacks instant.
2. **GKE & Cloud Run Integration:** Cloud Run injects secrets natively (`--set-secrets`); GKE syncs them via External Secrets Operator (ESO) using Workload Identity.

---

## 3. How It Is Used in Real-World Production Apps
* **GitOps-Safe Secrets:** Argo CD syncs `ExternalSecret` YAML (no real passwords in Git), and ESO pulls `DB_PASSWORD`, `OPENAI_API_KEY`, and `JWT_SECRET` from Secret Manager into GKE.

---

## 4. What Is the Cost?
* **Always-Free Tier:** First **6 active secret versions** + **10,000 access operations/month** FREE.
* **Paid:** **`$0.06` per active secret version/month** + **`$0.03` per 10,000 access ops**. *(Disable/destroy unused old versions so you don't pay `$0.06/mo` per old version!)*
