# EKS Step 5 — Mini-Step 5.3: Create Secrets Manager (`voiceseek/eks/*`) & Media S3 Bucket

**Folder:** `eks/step-05-data-tier-and-ecr/`  
**Cost:** Secrets Manager `~$0.40/secret/mo` (prorated) | S3 = pay-per-GB  
**Previous:** [`02-create-rds-and-valkey-in-data-subnets.md`](./02-create-rds-and-valkey-in-data-subnets.md)  
**Next:** [`../step-06-ingress-alb-waf-and-dns/01-install-aws-load-balancer-controller.md`](../step-06-ingress-alb-waf-and-dns/01-install-aws-load-balancer-controller.md)

---

## 1. Secrets Manager Payloads (Encrypted with `alias/voiceseek-eks-kms`)
* **`voiceseek/eks/db`**: `{"DATABASE_URL": "postgresql://voiceseek_admin:<PW>@<RDS_HOST>:5432/voiceseek?sslmode=require"}`
* **`voiceseek/eks/redis`**: `{"REDIS_URL": "rediss://<VALKEY_HOST>:6379"}`
* **`voiceseek/eks/jwt`**: `{"JWT_ACCESS_SECRET": "<64-hex>", "JWT_REFRESH_SECRET": "<64-hex>"}`
* **`voiceseek/eks/telephony`**: `TELEPHONY_PROVIDER`, `TWILIO_*`, `OPENAI_API_KEY`, `STRIPE_*`

## 2. Media S3 Bucket
* Bucket: **`voiceseek-eks-media-043699392309`** (`us-east-2`), **Block All Public Access = ON**, **Versioning = Enabled**, **SSE-KMS (`alias/voiceseek-eks-kms`) + Bucket Key = Enabled**.

---

## 3. Verification & Next Step
Confirm all 4 secrets and S3 bucket exist, then set up Ingress & HTTPS in **[`../step-06-ingress-alb-waf-and-dns/01-install-aws-load-balancer-controller.md`](../step-06-ingress-alb-waf-and-dns/01-install-aws-load-balancer-controller.md)**.
