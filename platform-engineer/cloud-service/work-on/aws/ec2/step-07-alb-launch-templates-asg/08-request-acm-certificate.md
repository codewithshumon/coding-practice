# Mini-Step 7.3b: Request Free AWS ACM SSL Certificate (`us-east-2`) for `voiceseek.shumon.site` (`$0.00` FREE)

**Step:** Step 7 — Target Groups, ALBs, Launch Templates & Tiered ASGs (`step-07-alb-launch-templates-asg`)  
**Mini-Step:** `7.3b`  
**Previous:** [07-create-internal-dialer-alb.md](./07-create-internal-dialer-alb.md) (`voiceseek-dialer-internal-alb` + `/voiceseek/prod/dialer-url`)  
**Next:** `09-create-public-alb-and-routing.md` (`voiceseek-prod-alb` HTTPS `:443` + HTTP→HTTPS redirect + WAFv2)

---

## Why Request This Cert in `us-east-2` (Ohio)?
- Public ACM SSL/TLS certificates are **`$0.00` FREE** and auto-renew forever as long as the DNS validation CNAME stays in your DNS provider.
- **ALB (`us-east-2`)** requires an ACM certificate in **`us-east-2` (Ohio)** *(later when we add CloudFront in front, CloudFront uses a separate free ACM cert in `us-east-1`)*.
- Including **both** `voiceseek.shumon.site` and `api.voiceseek.shumon.site` matches both your browser domain (`voiceseek.shumon.site`) and your `/voiceseek/prod/frontend/api-url` SSM parameter (`https://api.voiceseek.shumon.site`) with zero SSL errors!

---

## Where to Go in the AWS Console

1. Press **`Alt+S`** → type **`Certificate Manager`** → open **AWS Certificate Manager (ACM)**.
2. **Region Check (CRITICAL):** Confirm **`US East (Ohio) us-east-2`** in the top-right!
3. Click **`Request`** → choose **`Request a public certificate`** → click **`Next`**.

---

## Quick Reference Table (`Request public certificate`)

| Exact Console Field Name | Value to Put | Cost Impact |
|---|---|---|
| **Fully qualified domain name (1)** | `voiceseek.shumon.site` | `$0.00` |
| **Add another name to this certificate** | `api.voiceseek.shumon.site` *(matches SSM `/voiceseek/prod/frontend/api-url`!)* | `$0.00` |
| **Validation method** | **`DNS validation - recommended`** | `$0.00` |
| **Key algorithm** | **`RSA 2048`** *(standard, widest ALB & TLS 1.3 compatibility)* | `$0.00` |
| **Tags** | `Name=voiceseek-prod-alb-cert`, `Environment=prod`, `Project=voiceseek`, `Tier=edge` | `$0.00` |

---

## Verification & Immediate Next Step (`DNS CNAME Validation`)
1. Click **`Request`**.
2. Open the new certificate → under **`Domains`**, copy the **`CNAME name`** and **`CNAME value`** for both `voiceseek.shumon.site` and `api.voiceseek.shumon.site` *(AWS generates 1 CNAME record per domain)*.
3. Add those CNAME record(s) in your **`shumon.site` DNS panel** (if using **Cloudflare**, keep Proxy status **`DNS only` (grey cloud)** so AWS ACM sees the CNAME cleanly!).
4. Wait ~1–5 minutes until ACM **Status** turns green **`Issued`**, then send a screenshot — next (`7.3c`) we create **`voiceseek-prod-alb`** with HTTPS `:443` + WAFv2!
