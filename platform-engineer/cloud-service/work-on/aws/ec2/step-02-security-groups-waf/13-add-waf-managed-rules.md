# Mini-Step 2.3b: Name Web ACL & Add 4 AWS-Managed Rule Groups (`voiceseek-prod-waf`)

**Step:** Step 2 — Security Groups, NACLs & WAF (`step-02-security-groups-waf`)  
**Mini-Step:** `2.3b`  
**Previous:** [12-create-waf-web-acl-basics.md](./12-create-waf-web-acl-basics.md) (`Tell us about your app`, `Skip for now`, `Regional ALB` resource type, `Build your own pack`)  
**Next:** `14-add-waf-rate-limit-and-create.md` (Sub-part `2.3c` — Add Rate-Based Rule `1,500 req / 5 min` & Create `voiceseek-prod-waf`)

---

## Where to Go in the AWS Console

You are already on **`Create protection pack (web ACL)`** with **`Build your own pack from all of the protections AWS WAF offers`** selected and the **`Add rules`** drawer open on the right.

---

## Quick Reference Table (`Name and describe` + `Add rules → AWS-managed rule group`)

| # | Console Section / Exact Field | Value to Put | Cost Impact | Mutability |
|---|---|---|---|---|
| 1 | **Name and describe → Name** | `voiceseek-prod-waf` | `$5.00/mo` base Web ACL (prorated hourly) | **Immutable** |
| 2 | **Name and describe → Description - optional** | `Layer-7 OWASP, SQLi, bad inputs, IP reputation, and rate limiting for VoiceSeek Public ALB` | Free | Mutable anytime |
| 3 | **Customize protection pack → Logging destination** | Leave blank for now *(configured in Step 9 Observability)* | `$0` | Mutable anytime |
| 4 | **Customize protection pack → Security Analytics** | Leave **`Include in cross-Region analytics`** unchecked | `$0` | Mutable anytime |
| 5 | **Add rules drawer → Rule type** | Select **`AWS-managed rule group`** → click **`Next`** | — | — |
| 6 | **Managed Rule Group 1** | **`Core rule set`** (`AWSManagedRulesCommonRuleSet`) — **Add to web ACL** | `$1.00/mo` (prorated) | Mutable anytime |
| 7 | **Managed Rule Group 2** | **`SQL database`** (`AWSManagedRulesSQLiRuleSet`) — **Add to web ACL** | `$1.00/mo` (prorated) | Mutable anytime |
| 8 | **Managed Rule Group 3** | **`Known bad inputs`** (`AWSManagedRulesKnownBadInputsRuleSet`) — **Add to web ACL** | `$1.00/mo` (prorated) | Mutable anytime |
| 9 | **Managed Rule Group 4** | **`Amazon IP reputation list`** (`AWSManagedRulesAmazonIpReputationList`) — **Add to web ACL** | `$1.00/mo` (prorated) | Mutable anytime |

> [!CAUTION]
> **Avoid Paid Add-On Rule Groups Here:**
> Do **NOT** turn on `AWS WAF Bot Control`, `Account takeover prevention`, `Account creation fraud prevention`, or `Anti-DDoS AMR` — those add **`$10–$20+/month` plus per-request surcharges** on top of the standard `$1/mo` rule fee! Only enable the **4 Free-Tier AWS Managed Rule Groups** listed above (`$1/mo` each rule slot).

---

## Field-by-Field Deep Dive

### 1. Name & Description (`voiceseek-prod-waf`)
* **Why `voiceseek-prod-waf`?** Also serves as your **CloudWatch metric name** (`AllowedRequests` / `BlockedRequests`). Name cannot contain spaces and is **immutable** once created.

### 2. Why Leave Logging & Cross-Region Security Analytics Unchecked Now?
* **Logging (`aws-waf-logs-*`):** CloudWatch WAF logs can ingest large volumes on noisy scans; we design all log retention (`14–30 days`) and KMS encryption cleanly in **Step 9 (Observability)**.
* **Cross-Region Security Analytics:** Sends logs to a central analytics store; unnecessary and adds data processing overhead for a single-region learning stack.

### 3. Why These Exact 4 AWS Managed Rule Groups?

1. **`Core rule set` (`AWSManagedRulesCommonRuleSet` — 700 WCUs):**
   * Protects against the **OWASP Top 10**: Cross-Site Scripting (**XSS**), Local/Remote File Inclusion (**LFI/RFI**), restricted user agents, and malformed HTTP requests (`SizeRestrictions_BODY`, `NoUserAgent_HEADER`).
   * *Production Gotcha:* If Next.js or file uploads send request bodies `> 8 KB`, `SizeRestrictions_BODY` in `Core rule set` can block legitimate large uploads unless you override that single sub-rule to `Count` or exclude `/api/upload/*`!
2. **`SQL database` (`AWSManagedRulesSQLiRuleSet` — 200 WCUs):**
   * Blocks SQL Injection payloads (`UNION SELECT`, `' OR 1=1--`, tautologies, hex-encoded SQL) in URI paths, query strings, JSON bodies, and cookies before they ever hit NestJS or PostgreSQL.
3. **`Known bad inputs` (`AWSManagedRulesKnownBadInputsRuleSet` — 200 WCUs):**
   * Blocks critical CVEs and exploitation patterns like **Log4j (`Log4JRCE`)**, Spring4Shell, invalid `Host` headers, and localhost SSRF attempts.
4. **`Amazon IP reputation list` (`AWSManagedRulesAmazonIpReputationList` — 25 WCUs):**
   * Dynamically updated by AWS Threat Intelligence with IPs known for active botnets, brute-force scanners, and reconnaissance (`Recon` / `MaliciousIP`). Drops junk bot traffic **before** your EC2 CPU ever touches it.

* **WCU Capacity Budget Check:**
  * `700 + 200 + 200 + 25 = 1,125 WCUs` (+ `2` WCUs for our Rate-Based Rule = `1,127 WCUs`), comfortably inside AWS's **`5,000 WCU`** max limit per Web ACL (first `1,500 WCUs` included at standard `$1/rule` pricing!).

---

## Verification & Immediate Next Step

1. Fill **`Name`** = `voiceseek-prod-waf` and **`Description`** under **`Name and describe`**.
2. In the right-hand **`Add rules`** drawer, select **`AWS-managed rule group`** and click **`Next`**.
3. Send a screenshot of the **`AWS-managed rule group`** list in the drawer so we toggle ONLY the exact 4 free rule groups before saving!
