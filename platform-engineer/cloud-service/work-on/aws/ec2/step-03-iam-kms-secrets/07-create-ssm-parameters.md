# Mini-Step 3.4c: Store Non-Secret Config in SSM Parameter Store (`$0.00` FREE)

**Step:** Step 3 — IAM Roles, KMS Encryption, IMDSv2 & Secrets Manager (`step-03-iam-kms-secrets`)  
**Mini-Step:** `3.4c`  
**Previous:** [06-create-telephony-secret.md](./06-create-telephony-secret.md) (`voiceseek/prod/telephony`)  
**Next:** `Step 4 — Managed Production Data Tier (RDS Multi-AZ, RDS Proxy, ElastiCache & S3)` (`../step-04-managed-data-tier/`)

---

## Where to Go in the AWS Console

* **Keyboard Shortcut (`Alt+S`):** Press `Alt+S` (`Option+S` on macOS) → type `Parameter Store` → click **Parameter Store** *(under Systems Manager)*.
* **Region Check:** Confirm **`Ohio (us-east-2)`** is selected in the top-right header.
* Click the orange **`Create parameter`** button (repeat for each of the 4 parameters below).

---

## Quick Reference Table (Create These 4 Standard Parameters)

| # | Exact Field: `Name` | `Tier` | `Type` | `Data type` | `Value` | Cost Impact | Mutability |
|---|---|---|---|---|---|---|---|
| **1** | `/voiceseek/prod/cors-origin` | **`Standard`** | **`String`** | `text` | `https://voiceseek.shumon.site` | **`$0.00` FREE** | Mutable anytime (versioned) |
| **2** | `/voiceseek/prod/dialer-concurrency` | **`Standard`** | **`String`** | `text` | `50` | **`$0.00` FREE** | Mutable anytime |
| **3** | `/voiceseek/prod/log-level` | **`Standard`** | **`String`** | `text` | `info` | **`$0.00` FREE** | Mutable anytime |
| **4** | `/voiceseek/prod/frontend/api-url` | **`Standard`** | **`String`** | `text` | `https://api.voiceseek.shumon.site` | **`$0.00` FREE** | Mutable anytime |

*(Optional `Tags` on each: `Environment = prod`, `Project = voiceseek`.)*

> [!WARNING]
> **Cost Trap (`Standard` vs. `Advanced`):**
> * Always keep **Tier = `Standard`** (`$0.00` FREE up to 10,000 parameters, up to 4 KB per value).
> * **`Advanced`** charges `$0.05/month` per parameter + `$0.05 per 10,000 API calls` (only needed for `>4 KB` configs or TTL expiration policies).

---

## Field-by-Field Deep Dive

### 1. Why Put These 4 in SSM Parameter Store Instead of Secrets Manager?
* **Cost Efficiency:** Secrets Manager costs `$0.40/secret/mo`; SSM **Standard** Parameter Store costs **`$0.00`**. Putting non-secret settings (`log-level`, `cors-origin`, concurrency limits, public API URL) in Parameter Store saves money at scale across dozens of microservices.
* **Fast Tuning Without Rebuilding AMIs or Redeploying Code:** Want to temporarily switch Backend logs from `info` → `debug` or throttle Dialer concurrency from `50` → `20` during an outage? Update `/voiceseek/prod/log-level` in SSM and reload `systemd` (`systemctl reload` / ASG refresh) — zero Git commits or image rebuilds required!
* **Why `/voiceseek/prod/frontend/api-url` Lives Under `/frontend/`:**
  * Remember your `voiceseek-frontend-ec2-role` inline policy (`02-create-frontend-iam-role.md`)! It scoped SSM reads strictly to `arn:aws:ssm:us-east-2:043699392309:parameter/voiceseek/prod/frontend/*`, while Backend & Dialer can read all `/voiceseek/prod/*`.

### 2. Parameter Types (`String` vs. `StringList` vs. `SecureString`)
* **`String`:** Plain text (`https://voiceseek.shumon.site`, `50`, `info`).
* **`StringList`:** Comma-separated lists (`a,b,c`).
* **`SecureString`:** Encrypted with KMS inside Parameter Store (also **FREE** for Standard tier with AWS-managed key `aws/ssm`, or `$0` extra with your CMK!). Many startups store low-cost static secrets in `SecureString` and reserve Secrets Manager (`$0.40/mo`) strictly for **RDS auto-rotating passwords** or cross-account secrets!

### 3. Traffic Path Reminder (`$0` Internet Egress!)
* When EC2 instances fetch these parameters on boot via `/opt/voiceseek/bin/fetch-env.sh`, traffic routes privately through your **`voiceseek-prod-ssm-vpce` Interface Endpoint (`vpce-09174d0dab65eeea7`)** — never leaving AWS!

---

## Verification & Immediate Next Step

1. Create all **4 Standard parameters** (`/voiceseek/prod/cors-origin`, `/voiceseek/prod/dialer-concurrency`, `/voiceseek/prod/log-level`, `/voiceseek/prod/frontend/api-url`).
2. Send a screenshot of the **`Parameter Store → My parameters`** table showing all 4 parameters!
3. Once verified, **Step 3 (`IAM Roles, KMS Encryption, IMDSv2 & Secrets Manager`) is 100% COMPLETE**, and we move to **Step 4: Managed Production Data Tier (RDS PostgreSQL Multi-AZ, RDS Proxy, ElastiCache Redis & S3 Buckets)**!
