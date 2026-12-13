# Step 3 — Mini-Step 3.3: Create Regional AWS WAFv2 Web ACL (`security-waf.tf`)

**Folder:** `instructions/step-03-security-waf-and-cli-check/`  
**Target File:** [`../../security-waf.tf`](../../security-waf.tf) (`L82-L88`, `L167-L237`)  
**Cost:** `$5.00/mo` Web ACL + `$1.00/mo` per Managed Rule Group when applied (`$0.00` local code)  
**Previous:** [`02-configure-isolated-data-nacl.md`](./02-configure-isolated-data-nacl.md)  
**Next:** [`04-run-fmt-init-and-validate.md`](./04-run-fmt-init-and-validate.md)

---

## 1. What You Need to Do

Define `aws_wafv2_web_acl.alb` (`scope = "REGIONAL"`, `default_action { allow {} }`) with:
1. `dynamic "rule"` looping over `local.waf_managed_rules` (`AmazonIpReputationList` priority `10`, `KnownBadInputsRuleSet` `30`, `SQLiRuleSet` `40`, `CommonRuleSet` `50`).
2. Custom `voiceseek-rate-limit-1500` (`priority = 20`, `limit = 1500` per IP) using `scope_down_statement { not_statement { ... uri_path starts_with "/webhooks/" } }`.

---

## 2. Why We Are Doing It

* **Cheapest/Fastest Rules First (`10` IP Rep → `20` Rate Limit → `30–50` Heavy Regex):** Drops known botnets and IP floods before spending WCUs inspecting payloads.
* **`not_statement` Exempting `/webhooks/`:** Twilio/Telnyx/Stripe burst callbacks share small pools of NAT/webhook IPs and can exceed `1,500 req / 5 min` during campaign spikes; NestJS verifies webhook HMAC signatures instead.

---

## 3. What Will Happen After Doing It

* `voiceseek-prod-waf` is ready in `us-east-2` (`1,127` WCUs) and gets attached directly to the Public ALB in `Step 6` (`alb-asg.tf`).
