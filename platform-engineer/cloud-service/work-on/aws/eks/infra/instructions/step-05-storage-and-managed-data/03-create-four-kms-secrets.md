# Step 5 — Mini-Step 5.3: Create 4 KMS-Encrypted Secrets Manager Secrets

**Folder:** `instructions/step-05-storage-and-managed-data/`  
**Target File:** `../../storage-data.tf`  
**Cost:** `$0.40/secret/mo` (prorated; `recovery_window_in_days = 0` for clean teardown)  
**Previous:** [`02-create-rds-postgres-and-valkey.md`](./02-create-rds-postgres-and-valkey.md)  
**Next:** [`../step-06-addons-karpenter-and-jenkins/01-install-karpenter-and-nodepool.md`](../step-06-addons-karpenter-and-jenkins/01-install-karpenter-and-nodepool.md)

---

## 1. What You Need to Do

Create **4 KMS-encrypted `aws_secretsmanager_secret` + `aws_secretsmanager_secret_version` pairs** (`recovery_window_in_days = 0`):
1. `voiceseek/eks/db` — `{"DATABASE_URL": "postgresql://voiceseek:<pw>@<rds_host>:5432/voiceseek?sslmode=require"}`
2. `voiceseek/eks/redis` — `{"REDIS_URL": "rediss://<valkey_primary_endpoint>:6379"}`
3. `voiceseek/eks/jwt` — auto-generated 64-char hex `JWT_ACCESS_SECRET` + `JWT_REFRESH_SECRET` (`random_id`)
4. `voiceseek/eks/telephony` — placeholder JSON keys (`TELEPHONY_PROVIDER`, `TWILIO_*`, `OPENAI_API_KEY`, `STRIPE_*`) with `lifecycle { ignore_changes = [secret_string] }` so real keys updated manually in AWS never get overwritten by Terraform!

---

## 2. Why We Are Doing It

* **Zero password typing!** In Phase 1 you typed your RDS password and ran `openssl rand -hex 32` manually — Terraform wires `DATABASE_URL`, `REDIS_URL`, and JWT keys automatically and feeds them straight into External Secrets Operator!
* **`ignore_changes = [secret_string]` on `telephony`:** Lets you paste real Twilio/OpenAI/Stripe keys later via AWS Console/CLI without Terraform reverting them to placeholders.

---

## 3. What Will Happen After Doing It

* All 11 app environment keys are live in Secrets Manager and ready for ESO to sync into `voiceseek-prod / voiceseek-app-secrets`.
