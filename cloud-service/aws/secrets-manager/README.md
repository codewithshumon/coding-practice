# AWS Secrets Manager

## Short Summary (TL;DR)
* **What it is:** A managed encrypted vault for storing, auditing, and **automatically rotating** sensitive secrets (RDS database passwords, API keys, JWT signing keys, OAuth secrets).
* **How it works:** Encrypts secrets with AWS KMS; authorized workloads (EKS Pods via **External Secrets Operator** + IRSA, or EC2/Lambda via IAM) fetch secrets at runtime over TLS—never committing plaintext secrets to Git.
* **Real-world production use:** Stores RDS PostgreSQL credentials with automatic 30-day password rotation, synced into Kubernetes `Secret` objects by External Secrets Operator (ESO).
* **Cost:** **`$0.40/secret/month`** + **`$0.05` per 10,000 API calls**. *(Alternative: **SSM Parameter Store** Standard parameters are **`$0` free**, though without built-in RDS auto-rotation.)*

---

## 1. What Is AWS Secrets Manager?
**AWS Secrets Manager** eliminates hardcoded passwords, `.env` files, and unencrypted Kubernetes `Secret` YAML in Git. Every secret is encrypted at rest with KMS and every access is logged in **CloudTrail**.

---

## 2. How Does It Work?
1. **Store:** Save JSON secrets (e.g., `prod/rds/postgres` containing `username`, `password`, `host`).
2. **Sync to Kubernetes (ESO):** In EKS, **External Secrets Operator (ESO)** uses an IAM Role (IRSA) to read from Secrets Manager and create/update native Kubernetes `Secret`s inside `prod` automatically.
3. **Automatic Rotation:** Secrets Manager can run a Lambda function every 30 days to generate a new RDS password, update RDS, and update the secret—with zero app downtime.

---

## 3. How It Is Used in Real-World Production Apps
* **GitOps-Safe Secrets:** Argo CD syncs an `ExternalSecret` YAML (which contains *only* the secret name/key path, **zero** secret values!) from GitHub, and ESO pulls the real password from Secrets Manager into EKS.
* **Non-Rotating App Secrets Cost Tip:** Teams often put auto-rotating DB passwords in **Secrets Manager** (`$0.40/mo`), and non-rotating config/API keys in **SSM Parameter Store** (`SecureString`, `$0.00/mo` up to 10,000 parameters).

---

## 4. What Is the Cost?
* **Per Secret:** **`$0.40/month`** (pro-rated hourly).
* **API Calls:** **`$0.05` per 10,000 `GetSecretValue` calls** (use caching in ESO/SDKs so Pods don't poll every second).
* **SSM Parameter Store Alternative:** Standard `SecureString` parameters = **`$0.00` (Free)**! Advanced parameters = `$0.05/month`.
