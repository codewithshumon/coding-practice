# Mini-Step 2.3a: Create AWS WAFv2 Web ACL — Describe Web ACL (`voiceseek-prod-waf`)

**Step:** Step 2 — Security Groups, NACLs & WAF (`step-02-security-groups-waf`)  
**Mini-Step:** `2.3a`  
**Previous:** [11-associate-data-nacl-subnets.md](./11-associate-data-nacl-subnets.md) (`voiceseek-prod-data-nacl` — `acl-022d71b3c353823e8` associated with 3 Data Subnets)  
**Next:** `13-add-waf-managed-rules.md` (Sub-part `2.3b` — Add the 4 AWS Managed Rule Groups on Step 2 of the WAF Wizard)

---

## Where to Go in the AWS Console

* **Keyboard Shortcut (`Alt+S`):** Press `Alt+S` (`Option+S` on macOS) → type `WAF` → click **WAF & Shield**.
* **Left Sidebar:** Under **AWS WAF**, click **`Protection packs (web ACLs)`** *(new AWS console name for Web ACLs)*, OR click **`Create protection pack (web ACL)`** directly from the landing page.
* **Region Check (IMPORTANT):** Confirm **`US East (Ohio)`** (`us-east-2`) is selected in the Region dropdown / header.

---

## Quick Reference Table (WAF Wizard — Step 1: `Describe web ACL and associate it to AWS resources`)

| # | Exact Console Field Name | Value to Put | Cost Impact | Mutability |
|---|---|---|---|---|
| 1 | **Resource type** | **`Regional resources`** *(Application Load Balancers, API Gateway, ...)* | `$5.00/mo` base + `$1.00/mo` per rule (~`$10/mo` total, prorated hourly `~$0.014/hr`) | Immutable (must recreate to switch Regional ↔ CloudFront) |
| 2 | **Region** | **`US East (Ohio)`** (`us-east-2`) | Same | Immutable |
| 3 | **Name** | `voiceseek-prod-waf` | Included | Immutable |
| 4 | **Description - optional** | `Layer-7 OWASP, SQLi, bad inputs, IP reputation, and rate limiting for VoiceSeek Public ALB` | Free | Mutable anytime |
| 5 | **CloudWatch metric name** | `voiceseek-prod-waf` *(auto-filled from Name)* | Free (standard metrics) | Mutable anytime |
| 6 | **Associated AWS resources** | **Leave empty for now** *(do not click Add AWS resources yet)* | Free | Mutable anytime (we associate `voiceseek-prod-alb` in Step 7) |
| 7 | **Tags - optional** *(bottom, if shown on Step 1)* | `Environment = prod`, `Project = voiceseek` | Free | Mutable anytime |

> [!NOTE]
> **Cost Transparency (`~$0.014/hour`):**
> * AWS WAFv2 charges **`$5.00/month`** per Web ACL + **`$1.00/month`** per rule/managed rule group (`$10.00/month` total for 1 Web ACL + 4 Managed Rule Groups + 1 Rate Limit Rule) + `$0.60` per 1M requests.
> * Since it is prorated by the hour, keeping it during practice costs only **`~$0.014/hour` (`~$0.33/day`)**, and we will delete it cleanly in the final teardown runbook.

---

## Field-by-Field Deep Dive

### 1. Resource type (`Regional resources` vs. `Amazon CloudFront distributions`)
* **Exact Value:** **`Regional resources`**
* **Why We Put That Value:**
  * In AWS WAFv2, you choose **where** the firewall inspects HTTP/HTTPS requests:
    * **`Regional resources` (`us-east-2`):** Attaches directly to your **Public Application Load Balancer (`voiceseek-prod-alb`)** in Step 7 (or API Gateway / Cognito). Works immediately with ALB DNS / Route 53 even before CloudFront is added.
    * **`Amazon CloudFront distributions` (`Global / us-east-1`):** Runs at 400+ CloudFront edge POPs globally in front of CloudFront.
  * **Enterprise Pattern:** Many teams run WAF on **CloudFront** (if all traffic uses CloudFront) AND lock `voiceseek-alb-sg` to CloudFront's Managed Prefix List; other teams attach a **Regional WAF** directly to the Public ALB when ALB handles direct webhooks (`/webhooks/twilio`, `/webhooks/stripe`) or WebSockets (`Socket.IO`) without CloudFront caching overhead. Starting with **Regional (`us-east-2`)** pairs directly with our `voiceseek-prod-alb` in Step 7.
* **Gotchas / Interview Notes:** **Immutable!** You cannot move a Regional Web ACL to CloudFront (you must create a separate `Global` Web ACL in `us-east-1` for CloudFront).

### 2. Region
* **Exact Value:** **`US East (Ohio)`** (`us-east-2`)
* **Why We Put That Value:** Must match the exact region of your Public ALB (`us-east-2`).

### 3. Name & CloudWatch metric name
* **Exact Values:** `voiceseek-prod-waf`
* **Why We Put That Value:** Matches our `voiceseek-prod-*` naming convention; AWS automatically copies the Name into **CloudWatch metric name** (alphanumeric, `-`, `_` only — no spaces), which is where you monitor `AllowedRequests`, `BlockedRequests`, and `CountedRequests` in Step 9.
* **Gotchas / Interview Notes:** Web ACL **Name** is **immutable** once created.

### 4. Description
* **Exact Value:** `Layer-7 OWASP, SQLi, bad inputs, IP reputation, and rate limiting for VoiceSeek Public ALB`
* **Why We Put That Value:** Clearly documents all 5 Layer-7 protections enforced by this Web ACL.

### 5. Associated AWS resources
* **Exact Value:** **Leave empty for now**
* **Why We Put That Value:** Our Public ALB (`voiceseek-prod-alb`) hasn't been created yet (that happens in **Step 7**). WAF lets you create the Web ACL and all its rules now, then associate the ALB later with zero downtime.

---

## Verification & Immediate Next Step

1. Verify **Resource type** = `Regional resources`, **Region** = `US East (Ohio)`, **Name** = `voiceseek-prod-waf`, and **Associated AWS resources** is empty.
2. Click **`Next`** (orange button at bottom-right) to land on **Step 2: Add rules and rule groups**.
3. Send a screenshot of **Step 2 (`Add rules and rule groups`)** so we can add the 4 AWS Managed Rule Groups in **Mini-Step `2.3b`**!
