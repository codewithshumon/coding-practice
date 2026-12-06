# Secrets Management (Zero-Secret Production Architecture)

## Short Summary (TL;DR)
* **What it is:** The security practice and tooling for storing, distributing, auditing, and rotating sensitive credentials (DB passwords, API keys, TLS private keys, JWT signing keys) **without ever storing plaintext secrets in Git, Docker images, or code**.
* **How it works:** Secrets live in an encrypted vault (**AWS Secrets Manager**, **Azure Key Vault**, **GCP Secret Manager**, or **HashiCorp Vault**) and are injected into workloads at runtime via **IAM / Workload Identity** (or synced to K8s via **External Secrets Operator**).
* **Real-world production use:** Eliminates `.env` leaks in GitHub, enforces 30–90 day secret rotation, audits every secret read in CloudTrail/Audit Logs, and keeps GitOps (`Argo CD`) 100% secret-free.
* **Cost:** **External Secrets Operator & `gitleaks` are `$0` (Free)**; cloud vaults are super cheap (**GCP Secret Manager** `$0.06/version/mo`, **Azure Key Vault** `$0.03/10k` ops, **AWS Secrets Manager** `$0.40/secret/mo`, **SSM Parameter Store** `$0`).

---

## 1. Golden Rules of Production Secrets Management
1. **Never commit secrets to Git** (even in private repos—Git history lives forever!).
2. **Never bake secrets into Docker images** (`ENV` or `ARG` in `Dockerfile` can be read with `docker history`).
3. **Never share 1 root/admin secret across `dev`, `staging`, and `prod`.**
4. **Use OIDC / Workload Identity first**—the best secret is *no static secret at all*!

---

## 2. How Does It Work in Modern Stacks?
1. **CI/CD Auth:** GitHub Actions / GitLab / Jenkins use **OIDC** (no `AWS_ACCESS_KEY_ID`).
2. **App Runtime Secrets:** ECS injects from Secrets Manager (`ValueFrom`); Kubernetes uses **External Secrets Operator (ESO)** + IRSA/Workload Identity to sync into K8s `Secret`s (encrypted with KMS in `etcd`).
3. **Pre-Commit Prevention:** `gitleaks` / GitHub Push Protection blocks commits containing accidental API keys before they reach GitHub.

---

## 3. How It Is Used in Real-World Production Apps
* **VoiceSeek / Polyglot APIs:** `DB_USER`, `DB_PASSWORD`, `JWT_SECRET`, `OPENAI_API_KEY` live in AWS Secrets Manager / Key Vault / GCP Secret Manager and are injected only at container boot.

---

## 4. What Is the Cost?
* **ESO / Sealed Secrets / SOPS / Gitleaks:** **`$0.00` (Free)**.
* **Cloud Vaults:** `$0` (SSM Parameter Store) to `$0.06–$0.40/secret/month`.
