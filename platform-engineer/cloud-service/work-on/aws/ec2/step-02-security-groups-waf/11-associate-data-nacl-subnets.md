# Mini-Step 2.2d: Associate the 3 Isolated Data Subnets with `voiceseek-prod-data-nacl`

**Step:** Step 2 — Security Groups, NACLs & WAF (`step-02-security-groups-waf`)  
**Mini-Step:** `2.2d`  
**Previous:** [10-edit-data-nacl-outbound-rules.md](./10-edit-data-nacl-outbound-rules.md) (`Outbound rules` on `acl-022d71b3c353823e8`)  
**Next:** `12-create-waf-web-acl.md` (Sub-part `2.3` — AWS WAFv2 Web ACL with AWS Managed Rules & Rate Limiting)

---

## Where to Go in the AWS Console

1. On your current **`acl-022d71b3c353823e8 / voiceseek-prod-data-nacl`** page, click the **`Subnet associations`** tab (right next to `Outbound rules`).
2. Click the **`Edit subnet associations`** button on the right.
3. Check the boxes for **ONLY** the 3 **Isolated Data** subnets listed below (`voiceseek-prod-data-2a`, `2b`, `2c`), then click **`Save changes`**.
4. **Region Check:** Confirm **`Ohio (us-east-2)`** is selected in the top-right header.

---

## Quick Reference Table (`Edit subnet associations` Screen)

| # | Subnet Name | Subnet ID | CIDR | AZ | Action |
|---|---|---|---|---|---|
| **1** | `voiceseek-prod-data-2a` | `subnet-04dfe9d7b0583d601` | `10.0.160.0/21` | `us-east-2a` | **Check (Associate)** |
| **2** | `voiceseek-prod-data-2b` | `subnet-084636d4c442ee0a0` | `10.0.168.0/21` | `us-east-2b` | **Check (Associate)** |
| **3** | `voiceseek-prod-data-2c` | `subnet-0a2bd369b8b84563d` | `10.0.176.0/21` | `us-east-2c` | **Check (Associate)** |
| **4–6** | `voiceseek-prod-public-2a / 2b / 2c` | `subnet-0a47...`, `091b...`, `02ec...` | `10.0.0.0/20`–`32.0/20` | `2a/2b/2c` | **Leave UNCHECKED** (stay on Default NACL) |
| **7–9** | `voiceseek-prod-private-app-2a / 2b / 2c` | `subnet-01c8...`, `0ee6...`, `0e41...` | `10.0.64.0/19`–`128.0/19` | `2a/2b/2c` | **Leave UNCHECKED** (stay on Default NACL) |

> [!CAUTION]
> **Triple-Check Before Saving:**
> * If you accidentally check a **`public`** or **`private-app`** subnet here, this NACL's `DENY *` rules will immediately cut off HTTPS (`443`), DNS, and app traffic for those subnets!
> * **ONLY** check the 3 **`voiceseek-prod-data-*`** subnets!

---

## Field-by-Field Deep Dive

### 1. Subnet Associations (`1 Subnet ↔ Exactly 1 NACL`)
* **Exact Subnets Selected:**
  * `subnet-04dfe9d7b0583d601` (`voiceseek-prod-data-2a`)
  * `subnet-084636d4c442ee0a0` (`voiceseek-prod-data-2b`)
  * `subnet-0a2bd369b8b84563d` (`voiceseek-prod-data-2c`)
* **Why We Put That Value:**
  * Every subnet in AWS must be associated with **exactly one** Network ACL at a time. When you associate these 3 Data subnets with `acl-022d71b3c353823e8`, AWS **automatically disassociates** them from the VPC's permissive Default NACL (`acl-02e77f41d2dbf725b` — leaving 6 subnets on the Default NACL and 3 Data subnets on `voiceseek-prod-data-nacl`).
  * Why wait until after configuring Inbound (`2.2b`) & Outbound (`2.2c`) rules to associate? Because a brand-new NACL starts with `DENY *` — associating first would drop active traffic, whereas configuring rules first and associating last gives **zero downtime**.

### 2. Why Public and Private App Subnets Stay on the Default NACL (`Allow All`)
* **Production Best Practice:**
  * Public Subnets (`ALB`, `NAT Gateway`) receive requests from billions of unpredictable client IPs across the internet, and Private App EC2s call dynamic external APIs (Twilio/Telnyx/OpenAI/Stripe), `apt`/`dnf` mirrors, and AWS endpoints.
  * Trying to manage stateless ephemeral port rules on Public/Private App NACLs creates brittle outages and hits AWS's 20-rule limit fast.
  * Instead, **Security Groups** (`voiceseek-alb-sg` → `frontend-sg` → `backend-sg` → `internal-alb-sg` → `dialer-sg`) handle Public & Private App filtering cleanly, while **both Security Groups (`voiceseek-db-sg` / `rds-proxy-sg`) AND this Data NACL (`voiceseek-prod-data-nacl`)** lock down the predictable, isolated Data tier!
  * *(Exception in enterprise ops: Incident Response teams sometimes add a temporary low-numbered `Rule 10 DENY <attacker-IP>/32` on the Public NACL during an active DDoS/scan when WAF isn't enough.)*

---

## Verification & Immediate Next Step

1. Confirm **3 subnets selected** (`voiceseek-prod-data-2a`, `2b`, `2c` ONLY) and click **`Save changes`**.
2. Verify on the **`Subnet associations`** tab that **`3 Subnets`** are listed (`10.0.160.0/21`, `10.0.168.0/21`, `10.0.176.0/21`) — and on the main **`Network ACLs`** table, `voiceseek-prod-data-nacl` shows **`3 Subnets`** while the Default NACL shows **`6 Subnets`**.
3. Send a screenshot to finish Sub-part `2.2` and move to **Sub-part `2.3`: AWS WAFv2 Web ACL**!
