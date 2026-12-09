# Mini-Step 3.4a: Store JWT Signing Secret in AWS Secrets Manager (`voiceseek/prod/jwt`)

**Step:** Step 3 — IAM Roles, KMS Encryption, IMDSv2 & Secrets Manager (`step-03-iam-kms-secrets`)  
**Mini-Step:** `3.4a`  
**Previous:** [04-create-dialer-iam-role.md](./04-create-dialer-iam-role.md) (`voiceseek-dialer-ec2-role` — `Permissions policies (3)`)  
**Next:** `06-create-telephony-secret.md` (`voiceseek/prod/telephony`)

---

## Where to Go in the AWS Console

* **Keyboard Shortcut (`Alt+S`):** Press `Alt+S` (`Option+S` on macOS) → type `Secrets Manager` → click **Secrets Manager**.
* **Region Check (CRITICAL):** Confirm **`Ohio (us-east-2)`** is selected in the top-right header! *(IAM switched you to `Global`; Secrets Manager is Regional and MUST match `us-east-2` where `voiceseek-prod-kms` and your VPC Endpoint live!)*
* Click the orange **`Store a new secret`** button.

---

## Quick Reference Table (`Secrets Manager → Store a new secret`)

| Wizard Step | Exact Console Field Name | Value to Put | Cost Impact | Mutability |
|---|---|---|---|---|
| **Step 1: Secret type** | **Secret type** | **`Other type of secret`** | `$0.40/mo` (`~$0.00055/hr`) | **Immutable** secret type |
| **Step 1: Key/value pairs** | **Row 1** | Key: `JWT_SECRET` \| Value: *(64-char random hex, e.g. from `openssl rand -hex 32`)* | Included | Mutable (creates new version) |
| **Step 1: Key/value pairs** | **Row 2** | Key: `JWT_REFRESH_SECRET` \| Value: *(distinct 64-char random hex)* | Included | Mutable |
| **Step 1: Key/value pairs** | **Row 3** | Key: `JWT_EXPIRES_IN` \| Value: `15m` | Included | Mutable |
| **Step 1: Key/value pairs** | **Row 4** | Key: `JWT_REFRESH_EXPIRES_IN` \| Value: `7d` | Included | Mutable |
| **Step 1: Encryption key** | **Encryption key** | Select **`voiceseek-prod-kms`** *(NOT `aws/secretsmanager`!)* | Uses your `$1/mo` CMK | Mutable anytime |
| **Step 2: Configure secret** | **Secret name** | `voiceseek/prod/jwt` | Included | **Immutable** |
| **Step 2: Configure secret** | **Description - optional** | `JWT signing and refresh token secrets for VoiceSeek NestJS Backend` | Free | Mutable anytime |
| **Step 2: Configure secret** | **Tags** | `Name = voiceseek/prod/jwt`, `Environment = prod`, `Project = voiceseek`, `Tier = backend` | Free | Mutable anytime |
| **Step 3: Configure rotation** | **Automatic rotation** | Keep **Off / Disabled** *(use multi-key JWKS in app code before rotating JWT keys)* | `$0` | Mutable anytime |

> [!WARNING]
> **Check Region in Top-Right (`us-east-2`)!**  
> Coming from IAM (`Global`), AWS often drops you into `N. Virginia (us-east-1)` when opening Secrets Manager. Switch to **`Ohio (us-east-2)`** first, otherwise **`voiceseek-prod-kms`** won't appear in the Encryption key dropdown and your Backend EC2 IAM policy (`us-east-2`) won't match!

---

## Field-by-Field Deep Dive

### 1. Secret Type & Encryption Key (`voiceseek-prod-kms`)
* **Why pick `voiceseek-prod-kms` instead of default `aws/secretsmanager`?**
  * Notice how your IAM policies in `3.2a`–`3.2c` specifically enforce least privilege via your CMK (`2c0f4c51-bd14-4da7-8aa7-e2cd8542cbb9`):
    * `voiceseek-backend-ec2-role` can read **`voiceseek/prod/*`** and decrypt via `secretsmanager.us-east-2.amazonaws.com`.
    * `voiceseek-dialer-ec2-role` can ONLY read `db*` and `telephony*` — **NOT `jwt`**!
    * `voiceseek-frontend-ec2-role` has **ZERO** Secrets Manager access!
  * Using `voiceseek-prod-kms` ensures every secret fetch goes through your audited CMK (`KeyId 2c0f4c51-...`).

### 2. Secret Name (`voiceseek/prod/jwt`)
* **Exact Value:** `voiceseek/prod/jwt`
* **Why `/` Path Hierarchy?**
  * Matches your IAM ARN wildcard `arn:aws:secretsmanager:us-east-2:043699392309:secret:voiceseek/prod/*` and cleanly separates `prod` from `staging`/`dev` in the same AWS account.
* **AWS ARN Gotcha (Classic Interview Question):**
  * When AWS creates `voiceseek/prod/jwt`, it appends 6 random characters to the ARN:  
    `arn:aws:secretsmanager:us-east-2:043699392309:secret:voiceseek/prod/jwt-AbCdEf`.  
  * That is why IAM policies MUST end with **`*`** (e.g. `secret:voiceseek/prod/*`), never exact-match without `-??????`!

### 3. Secrets Manager vs. SSM Parameter Store Separation (Sub-part `3.4`)
* **Secrets Manager (`$0.40/mo`):** For **sensitive credentials & rotatable secrets** (`db` password, `jwt` keys, Twilio/Stripe/OpenAI API keys) requiring CMK encryption, cross-account sharing, or automatic rotation.
* **SSM Parameter Store Standard (`$0.00` FREE):** For **non-sensitive runtime config** (`cors-origin`, `dialer-concurrency`, `log-level`) — we create those right after Secrets Manager in `3.4c`!

### 4. Sub-part `3.3` Note: Enforce IMDSv2 (Applied on Launch Templates in Step 7)
* Every EC2 instance fetches these secrets at boot/service-start into **RAM (`tmpfs` `/run/voiceseek/*.env`)** using temporary IAM Role credentials from EC2 Instance Metadata Service (**IMDSv2**):
  * `HttpTokens = required` (`V2 only — session token required via PUT`)
  * `HttpPutResponseHopLimit = 1`
* Blocking IMDSv1 stops SSRF attacks (even if a URL fetcher in Node.js is tricked into requesting `http://169.254.169.254/...`, simple GET requests return `401 Unauthorized` without the PUT token!).

---

## Verification & Immediate Next Step

1. Confirm Region is **`Ohio (us-east-2)`**, Secret name is **`voiceseek/prod/jwt`**, and Encryption key is **`voiceseek-prod-kms`**.
2. Click **`Store`**.
3. Send a screenshot of the **`Secrets`** table / `voiceseek/prod/jwt` page to move to **Mini-Step `3.4b`: Store Telephony/AI Secrets (`voiceseek/prod/telephony`)**!
