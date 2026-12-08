# Mini-Step 2.3c: Add Custom Rate-Based Rule (`1,500 req / 5 min`) & Create `voiceseek-prod-waf`

**Step:** Step 2 — Security Groups, NACLs & WAF (`step-02-security-groups-waf`)  
**Mini-Step:** `2.3c`  
**Previous:** [13-add-waf-managed-rules.md](./13-add-waf-managed-rules.md) (Added `CommonRuleSet`, `SQLiRuleSet`, `KnownBadInputsRuleSet`, `AmazonIpReputationList`)  
**Next:** `Step 3 — IAM Roles, KMS Encryption, IMDSv2 & Secrets Manager` (`../step-03-iam-kms-secrets/`)

---

## Where to Go in the AWS Console

On your current **`Create protection pack (web ACL)`** screen (with the 4 AWS-managed rule groups saved in the right-hand drawer):
1. Click the **`Add rule`** button right underneath `AWS-AWSManagedRulesAmazonIpReputationList` in the right-hand drawer.
2. Select **`Custom rule`** → click **`Next`** → select **`Rate-based rule`** → click **`Next`**.

---

## Quick Reference Table (`Add rules → Rate-based rule` Drawer)

| # | Exact Console Field Name | Value to Put | Cost Impact | Mutability |
|---|---|---|---|---|
| 1 | **Action** | **`Block`** *(already selected)* | `$1.00/mo` (prorated `~$0.0014/hr`) | Mutable anytime |
| 2 | **Rule name** | `voiceseek-rate-limit-1500` | Included | Immutable rule name |
| 3 | **Statement → Rate limit** | `1500` *(valid: `10`–`2,000,000,000`)* | — | Mutable anytime |
| 4 | **Statement → Evaluation window** | `5 minutes` *(default)* | — | Mutable anytime |
| 5 | **Rule configuration → Request aggregation** | **`Source IP address`** *(Origin server IP address)* | — | Mutable anytime |
| 6 | **Rule configuration → Scope of inspection and rate limiting** | **`Only consider requests that match the criteria in a rule statement`** → `does NOT match (NOT)` → `URI path` `Starts with string` **`/webhooks/`** | `$0` | Mutable anytime |
| 7 | **Custom response - optional** | Leave **unchecked** *(returns `403`, or optionally `Enable` with `429`)* | `$0` | Mutable anytime |
| 8 | **Add labels - optional** | Leave empty (`No labels`) | `$0` | Mutable anytime |
| 9 | **Save Rule & Create Web ACL** | Click **`Add rule`** (drawer), optionally reorder with **`Edit rule order`**, then click **`Create protection pack (web ACL)`** | Total fixed: `$10.00/mo` (`~$0.014/hr`) | — |

---

## Field-by-Field Deep Dive

### 1. Why `Rate-based rule` (`1500` per `5 minutes` = `5 req/sec` avg)?
* **What It Stops:** Layer-7 HTTP floods, credential stuffing (`POST /auth/login`), brute-force API scraping, and noisy misbehaving clients.
* **Why `1500`?** A normal VoiceSeek user loading Next.js pages + polling/WebSocket handshake sends ~20–100 HTTP requests in 5 minutes. `1,500` gives plenty of headroom for corporate NATs (several office users behind one IP) while blocking automated floods.
* **Gotcha:** Minimum rate limit AWS WAF supports is **`10`** requests per window (formerly `100`).

### 2. Request Aggregation: `Source IP address` vs. `IP address in header (X-Forwarded-For)`
* **Exact Value:** **`Source IP address`**
* **Why:** Because this Regional WAF attaches directly to your **Public ALB (`voiceseek-prod-alb`)**, the ALB sees the real client IP on the TCP connection (`Source IP address`).
* **Interview Gotcha:** Only use **`IP address in header (`X-Forwarded-For`)`** when your ALB sits behind an **external CDN/proxy like Cloudflare** (where TCP `Source IP` would be Cloudflare's edge IP instead of the visitor's IP, and `Fallback` must be configured safely so attackers can't spoof `X-Forwarded-For`!).

### 3. Scope-Down Statement: Excluding `/webhooks/` (`Twilio`, `Telnyx`, `Stripe`)
* **Why Exclude `/webhooks/` in VoiceSeek?**
  * Telephony providers (Twilio/Telnyx) and Stripe send burst call-status/billing webhooks from a **small pool of shared webhook IPs**. During a 500-call campaign burst, Twilio could easily send `> 1,500` `POST /webhooks/telephony` callbacks from one IP in 5 minutes!
  * Adding a **Scope-down statement (`NOT` URI path starts with `/webhooks/`)** protects your login/app routes at `1,500 req / 5 min` while ensuring legitimate telephony/payment webhooks are **never blocked** by IP rate limiting (webhooks are verified cryptographically via HMAC signatures inside NestJS instead).
* *(Alternative in production: Create a second higher rate-limit rule `10,000 req / 5 min` scoped specifically to `/webhooks/`.)*

### 4. Rule Priority Order (`Edit rule order`)
* In AWS WAF, rules execute in **top-to-bottom priority order** (lowest number first) until a **terminating action** (`Allow` or `Block`) matches:
  1. `AWS-AWSManagedRulesAmazonIpReputationList` *(25 WCU — cheapest/fastest check: drop known botnets first!)*
  2. `voiceseek-rate-limit-1500` *(2 WCU — drop flooders before running heavy regex inspection!)*
  3. `AWS-AWSManagedRulesKnownBadInputsRuleSet` *(200 WCU)*
  4. `AWS-AWSManagedRulesSQLiRuleSet` *(200 WCU)*
  5. `AWS-AWSManagedRulesCommonRuleSet` *(700 WCU)*
* *(Note: Putting cheaper/broad rules like IP Reputation & Rate Limit first is an AWS WAF best practice and makes CloudWatch metrics cleaner.)*

---

## Verification & Immediate Next Step

1. Click **`Add rule`** inside the Custom rule drawer to save `voiceseek-rate-limit-1500`.
2. (Optional) Click **`Edit rule order`** to place `AmazonIpReputationList` and `voiceseek-rate-limit-1500` at the top.
3. Click **`Create protection pack (web ACL)`** at the bottom of the main page.
4. Send a screenshot of your created **`voiceseek-prod-waf`** Protection pack summary page!
5. **Step 2 (`Security Groups, NACLs & WAF`) is COMPLETE** once verified — next up is **Step 3: IAM Roles, KMS Encryption, IMDSv2 & Secrets Manager**!
