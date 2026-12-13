# Step 4 — Mini-Step 4.2: Populate `voiceseek/prod/jwt` & `voiceseek/prod/telephony` Secrets

**Folder:** `push-aws/step-04-post-apply-secrets-and-alerts/`  
**Cost:** `$0.00` extra (Secrets Manager containers were already provisioned by Terraform)  
**Previous:** [`01-confirm-sns-billing-email.md`](./01-confirm-sns-billing-email.md)  
**Next:** [`../step-05-build-bundles-and-init-db/01-trigger-codepipeline-build-and-deploy.md`](../step-05-build-bundles-and-init-db/01-trigger-codepipeline-build-and-deploy.md)

---

## 1. What You Need to Do

Terraform created empty secret containers for `voiceseek/prod/jwt` and `voiceseek/prod/telephony` (and already populated `voiceseek/prod/db` with your RDS endpoint!). Now push your real app keys directly via AWS CLI (replace placeholder keys with your real Twilio/Telnyx/OpenAI/Stripe keys):

```bash
aws secretsmanager put-secret-value \
  --region us-east-2 \
  --secret-id voiceseek/prod/jwt \
  --secret-string '{
    "JWT_ACCESS_SECRET": "'"$(openssl rand -hex 32)"'",
    "JWT_REFRESH_SECRET": "'"$(openssl rand -hex 32)"'"
  }'

aws secretsmanager put-secret-value \
  --region us-east-2 \
  --secret-id voiceseek/prod/telephony \
  --secret-string '{
    "TELEPHONY_PROVIDER": "twilio",
    "TWILIO_ACCOUNT_SID": "ACxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx",
    "TWILIO_AUTH_TOKEN": "your_twilio_auth_token",
    "TWILIO_PHONE_NUMBER": "+15550000000",
    "OPENAI_API_KEY": "sk-...",
    "STRIPE_SECRET_KEY": "sk_test_...",
    "STRIPE_WEBHOOK_SECRET": "whsec_..."
  }'
```

*(Note: You do **not** need to update RDS or Valkey endpoints manually — `storage-data.tf` automatically writes `voiceseek/prod/db` and `/voiceseek/prod/redis-url`, and `alb-asg.tf` automatically writes `/voiceseek/prod/dialer-url`!)*

---

## 2. Why We Are Doing It

* Putting `aws_secretsmanager_secret_version` inside Terraform `.tf` files would store your Twilio, OpenAI, and JWT secrets in **plaintext inside `terraform.tfstate`** and `.tf` files.
* Setting secret values out-of-band via `put-secret-value` keeps every sensitive API key encrypted with `voiceseek-prod-kms` inside AWS Secrets Manager and **completely invisible** to Git and `terraform.tfstate`.

---

## 3. What Will Happen After Doing It

* Both `voiceseek/prod/jwt` and `voiceseek/prod/telephony` now hold active `AWSCURRENT` JSON secret versions encrypted by `alias/voiceseek-prod-kms`.
* When Backend & Dialer EC2 instances run `fetch-secrets.sh` at boot, `voiceseek-secrets.service` writes `/run/voiceseek/*.env` into RAM (`tmpfs`) with zero missing keys.
