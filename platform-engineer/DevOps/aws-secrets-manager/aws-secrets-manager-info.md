# AWS Secrets Manager (Encrypted Secrets, Rotation & Parameter Store)

## Short Summary (TL;DR)
* **What it is:** AWS's managed service for securely storing, auditing, versioning, and **automatically rotating** sensitive credentials (RDS passwords, API keys, OAuth tokens, JSON secrets).
* **How it works:** Encrypts values at rest with **AWS KMS**, gates reads with **IAM policies**, logs every access in **CloudTrail**, and optionally runs automatic **rotation Lambdas** without app downtime.
* **Real-world production use:** Syncing DB/API credentials to **EKS via External Secrets Operator (ESO)**, ECS `secrets:` injection, or EC2 tmpfs boot fetch—zero hardcoded secrets in code or `.env`!
* **Cost:** **`$0.40/secret/month`** + `$0.05/10k` API calls *(TIP: **SSM Parameter Store Standard `SecureString` is `$0.00` free** for static secrets up to 4 KB without auto-rotation!)*.

---

## 1. Secrets Manager vs SSM Parameter Store
* **Secrets Manager ($0.40/secret/mo):** Built-in **automatic RDS rotation**, cross-account replication, up to 64 KB.
* **SSM Parameter Store Standard ($0.00 FREE):** Great for non-rotating API keys, config URLs, and discovery paths (KMS encrypted `SecureString`, 4 KB limit, 10k free params!).

---

## 2. How Does It Work?
1. **Least-Privilege IAM:** Scope `secretsmanager:GetSecretValue` to exact ARN prefix (`secret:prod/app/*`)—never `*`.
2. **Cache in Memory:** Fetch once at startup or cache locally with TTL (don't call Secrets Manager on every HTTP request — avoids throttling and API charges!).
3. **Teardown Gotcha:** Deleted secrets enter a **7–30 day recovery window** unless force-deleted (`--force-delete-without-recovery`) during dev/Terraform teardown.

---

## 3. How It Is Used in Real-World Production Apps
* **Combined Pattern:** Dynamic/RDS passwords in **Secrets Manager** + service URLs/static flags in **SSM Parameter Store** (synced into K8s via **ESO**).

---

## 4. What Is the Cost?
* **Secrets Manager:** `$0.40/secret/month`.
* **SSM Parameter Store Standard:** **`$0.00` (Free)**.
