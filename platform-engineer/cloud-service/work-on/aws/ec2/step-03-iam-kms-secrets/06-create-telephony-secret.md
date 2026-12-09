# Mini-Step 3.4b: Store Telephony, AI & Payment Secrets in AWS Secrets Manager (`voiceseek/prod/telephony`)

**Step:** Step 3 — IAM Roles, KMS Encryption, IMDSv2 & Secrets Manager (`step-03-iam-kms-secrets`)  
**Mini-Step:** `3.4b`  
**Previous:** [05-create-jwt-secret.md](./05-create-jwt-secret.md) (`voiceseek/prod/jwt`)  
**Next:** `07-create-ssm-parameters.md` (`Sub-part 3.4c`: Non-Secret Config in SSM Parameter Store)

---

## Where to Go in the AWS Console

* On your current **`AWS Secrets Manager → Secrets`** screen (`Ohio / us-east-2`), click **`Create ▾`** → **`Store a new secret`** (or **`Store a new secret`** button in top-right).
* **Region Check:** Confirm **`Ohio (us-east-2)`** is still active.

---

## Quick Reference Table (`Secrets Manager → Store a new secret`)

| Wizard Step | Exact Console Field Name | Value to Put | Cost Impact | Mutability |
|---|---|---|---|---|
| **Step 1: Secret type** | **Secret type** | **`Other type of secret`** | `$0.40/mo` (`~$0.00055/hr`) | **Immutable** |
| **Step 1: Key/value pairs** | **Row 1** | `TELNYX_API_KEY` = `KEY_practice_telnyx_placeholder` | Included | Mutable (new version) |
| **Step 1: Key/value pairs** | **Row 2** | `TELNYX_WEBHOOK_PUBLIC_KEY` = `pub_practice_telnyx_webhook_placeholder` | Included | Mutable |
| **Step 1: Key/value pairs** | **Row 3** | `TWILIO_ACCOUNT_SID` = `AC_practice_twilio_sid_placeholder` | Included | Mutable |
| **Step 1: Key/value pairs** | **Row 4** | `TWILIO_AUTH_TOKEN` = `tok_practice_twilio_auth_placeholder` | Included | Mutable |
| **Step 1: Key/value pairs** | **Row 5** | `OPENAI_API_KEY` = `sk-practice-openai-key-placeholder` | Included | Mutable |
| **Step 1: Key/value pairs** | **Row 6** | `STRIPE_SECRET_KEY` = `sk_test_practice_stripe_placeholder` | Included | Mutable |
| **Step 1: Key/value pairs** | **Row 7** | `STRIPE_WEBHOOK_SECRET` = `whsec_practice_stripe_webhook_placeholder` | Included | Mutable |
| **Step 1: Encryption key** | **Encryption key** | Select **`voiceseek-prod-kms`** *(click the dropdown item!)* | Uses your `$1/mo` CMK | Mutable anytime |
| **Step 2: Configure secret** | **Secret name** | `voiceseek/prod/telephony` | Included | **Immutable** |
| **Step 2: Configure secret** | **Description - optional** | `Telephony, AI, and webhook API secrets for VoiceSeek Backend and Go Dialer` | Free | Mutable anytime |
| **Step 2: Configure secret** | **Tags** | `Name = voiceseek/prod/telephony`, `Environment = prod`, `Project = voiceseek`, `Tier = app` | Free | Mutable anytime |
| **Step 3: Configure rotation** | **Automatic rotation** | Keep **Off / Disabled** *(third-party API keys are rotated via vendor dashboard first)* | `$0` | Mutable anytime |

---

## Field-by-Field Deep Dive

### 1. Why Put These in `voiceseek/prod/telephony` (Shared by Backend + Dialer, Blocked From Frontend)?
* Look back at your 3 IAM roles from `3.2`:
  * **`voiceseek-frontend-ec2-role`:** Blocked from ALL Secrets Manager secrets (`0` access).
  * **`voiceseek-backend-ec2-role`:** Can read `voiceseek/prod/jwt`, `voiceseek/prod/telephony`, and `voiceseek/prod/db`.
  * **`voiceseek-dialer-ec2-role`:** Can read **ONLY** `voiceseek/prod/db*` and `voiceseek/prod/telephony*` (blocked from `jwt`!).
* Separating `jwt` and `telephony` into distinct Secrets Manager secrets lets IAM enforce least privilege cleanly per microservice!

### 2. Why Leave `Automatic rotation` Off for Third-Party API Keys?
* AWS's built-in **Managed Rotation** works seamlessly for **RDS PostgreSQL (`voiceseek/prod/db`)**, where AWS rotates the password inside RDS directly.
* External vendors (Twilio/Telnyx/OpenAI/Stripe) don't let AWS Lambda unilaterally rotate API tokens unless you write custom vendor API integration; for external keys, engineers rotate via vendor dashboard → update Secret version (`AWSCURRENT`) → trigger graceful systemd reload.

### 3. Note About `voiceseek/prod/db` (Database Secret)
* We will create the database credentials secret when provisioning **RDS PostgreSQL Multi-AZ** in **Step 4** (using RDS's native Secrets Manager integration or custom `voiceseek/prod/db` for RDS Proxy!).

---

## Verification & Immediate Next Step

1. Confirm **`voiceseek/prod/telephony`** is encrypted with **`voiceseek-prod-kms`** in **`us-east-2`**.
2. Click **`Store`**.
3. Send a screenshot of the **`Secrets`** table showing both `voiceseek/prod/jwt` and `voiceseek/prod/telephony` to move to **Mini-Step `3.4c`: Create Non-Secret Runtime Config in SSM Parameter Store (`$0.00`)**!
