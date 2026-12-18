# EKS Step 5 — Mini-Step 5.3: Create Secrets Manager (`voiceseek/eks/*`) & Media S3 Bucket

**Phase:** 1 (AWS Console + CLI) | **Folder:** `eks/step-05-data-tier-and-ecr/`  
**Cost:** Secrets Manager `~$0.40/secret/mo` (prorated) | S3 = pay-per-GB  
**Where to Go:** `Alt+S` → **`Secrets Manager`** (`Store a new secret`) AND **`S3`** (`Create bucket`)  
**Previous:** [`02-create-rds-and-valkey-in-data-subnets.md`](./02-create-rds-and-valkey-in-data-subnets.md)  
**Next:** [`../step-06-ingress-alb-waf-and-dns/01-install-aws-load-balancer-controller.md`](../step-06-ingress-alb-waf-and-dns/01-install-aws-load-balancer-controller.md)

---

## 1. Quick Reference Table — `4` Secrets (Encrypt ALL with `alias/voiceseek-eks-kms`)

| Secret Name | Required JSON Keys | Consumed By (via ESO in Step 7) |
|---|---|---|
| **`voiceseek/eks/db`** | `DATABASE_URL` (`postgresql://voiceseek_admin:<PW>@<RDS_HOST>:5432/voiceseek?sslmode=require`) | `backend`, `dialer`, `prisma-migrate Job` |
| **`voiceseek/eks/redis`** | `REDIS_URL` (`rediss://<VALKEY_HOST>:6379`) | `backend`, `dialer` |
| **`voiceseek/eks/jwt`** | `JWT_ACCESS_SECRET`, `JWT_REFRESH_SECRET` (64-hex random) | `backend` |
| **`voiceseek/eks/telephony`** | `TELEPHONY_PROVIDER`, `TWILIO_*`, `OPENAI_API_KEY`, `STRIPE_*` | `backend`, `dialer` |

## 2. Media S3 Bucket (`S3 → Create bucket`)
* **Bucket name:** **`voiceseek-eks-media-043699392309`** (`us-east-2`)
* **Block all public access:** **`ON` (Checked)**
* **Bucket Versioning:** **`Enabled`**
* **Encryption:** **`SSE-KMS`** → **`alias/voiceseek-eks-kms`** + **Bucket Key = `Enabled`** (cuts KMS API costs `99%`!)

---

## 3. Verification & Immediate Next Step
Confirm all `4` secrets and the S3 bucket exist, then move to **[`../step-06-ingress-alb-waf-and-dns/01-install-aws-load-balancer-controller.md`](../step-06-ingress-alb-waf-and-dns/01-install-aws-load-balancer-controller.md)**.
