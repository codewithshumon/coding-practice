# Mini-Step 2.2c: Configure Stateless Outbound Rules on `voiceseek-prod-data-nacl`

**Step:** Step 2 — Security Groups, NACLs & WAF (`step-02-security-groups-waf`)  
**Mini-Step:** `2.2c`  
**Previous:** [09-edit-data-nacl-inbound-rules.md](./09-edit-data-nacl-inbound-rules.md) (`Inbound rules` on `acl-022d71b3c353823e8`)  
**Next:** `11-associate-data-nacl-subnets.md` (Sub-part `2.2d` — Associate `voiceseek-prod-data-2a/2b/2c` with `acl-022d71b3c353823e8`)

---

## Where to Go in the AWS Console

1. First, click **`Save changes`** on your current `Edit inbound rules` screen.
2. You will return to **`acl-022d71b3c353823e8 / voiceseek-prod-data-nacl`**.
3. Click the **`Outbound rules`** tab, then click **`Edit outbound rules`**.
4. Click **`Add new rule`** for each of the **6 rules** below.
5. **Region Check:** Confirm **`Ohio (us-east-2)`** is selected in the top-right header.

---

## Quick Reference Table (`Edit outbound rules` Screen)

| Rule # | Type | Protocol | Port range | Destination | Allow/Deny | Purpose |
|---|---|---|---|---|---|---|
| **100** | `Custom TCP` | `TCP (6)` | `1024-65535` | `10.0.64.0/18` | **Allow** | Ephemeral return packets back to Backend/Dialer (`2a` + `2b`) |
| **110** | `Custom TCP` | `TCP (6)` | `1024-65535` | `10.0.128.0/19` | **Allow** | Ephemeral return packets back to Backend/Dialer (`2c`) |
| **200** | `All traffic` | `All` | `All` | `10.0.160.0/20` | **Allow** | Data `2a` + `2b` internal (RDS Proxy ↔ RDS, Multi-AZ sync, Redis) |
| **210** | `All traffic` | `All` | `All` | `10.0.176.0/21` | **Allow** | Data `2c` internal (Read Replica / Redis cluster sync) |
| **300** | `HTTPS (443)` | `TCP (6)` | `443` | `10.0.64.0/18` | **Allow** | Outbound to Secrets Manager / KMS / Logs PrivateLink endpoints (`2a` + `2b`) |
| **310** | `HTTPS (443)` | `TCP (6)` | `443` | `10.0.128.0/19` | **Allow** | Outbound to PrivateLink endpoints (`2c`) |
| **`*`** *(built-in)* | `All traffic` | `All` | `All` | `0.0.0.0/0` | **Deny** | Blocks any outbound exfiltration to Public Subnets or Internet |

> [!WARNING]
> **Why you MUST have Outbound `1024-65535` to `10.0.64.0/18` & `10.0.128.0/19`:**
> * When your NestJS Backend or Go Dialer connects **into** RDS (`5432`) or Redis (`6379`), its client socket picks a random **ephemeral port (`1024–65535`)**.
> * Because Network ACLs are **stateless**, PostgreSQL/Redis replies leaving the Data subnet **will be silently dropped** at Rule `*` unless Outbound Rules `100` & `110` explicitly allow `TCP 1024-65535` back to Private App subnets!

---

## Field-by-Field Deep Dive

### 1. Rules `100–110` (`Custom TCP 1024-65535` → Private App Subnets)
* **Exact Destinations:** `10.0.64.0/18` (`2a` + `2b`) and `10.0.128.0/19` (`2c`)
* **Why We Put Those Values:**
  * Mirrors your Inbound `5432` and `6379` rules in reverse! Every inbound TCP connection from Private App EC2s expects its query results to return on ephemeral ports `1024-65535` (Linux ephemeral ports are typically `32768-60999`, AWS NAT/LB/ALB uses `1024-65535`, so `1024-65535` is AWS's official recommendation).
* **Gotchas / Interview Notes:** In interviews, forgetting the **stateless outbound ephemeral return rule** is the #1 reason candidates' NACL designs break database queries in production!

### 2. Rules `200–210` (`All traffic` → Data Subnets `10.0.160.0/20` & `10.0.176.0/21`)
* **Exact Destinations:** `10.0.160.0/20` (`2a` + `2b`) and `10.0.176.0/21` (`2c`)
* **Why We Put Those Values:** Matches Inbound `200–210` so multi-AZ PostgreSQL replication, Read Replica streaming, RDS Proxy ↔ RDS traffic, and Redis replication work bidirectionally within the Data tier.

### 3. Rules `300–310` (`HTTPS 443` → Private App Subnets)
* **Exact Type:** `HTTPS (443)` (`TCP 6`, port `443`)
* **Why We Put Those Values:** Allows RDS Proxy (if placed in Data subnets) to initiate TLS `443` calls to your Secrets Manager & KMS PrivateLink Interface Endpoints (whose ENIs live inside Private App subnets `10.0.64.0/18` and `10.0.128.0/19`), completing the loop with Inbound Rules `300–310`!

### 4. Built-in Rule `*` (`DENY All traffic → 0.0.0.0/0`)
* **Why It Matters for Data Exfiltration Protection:**
  * Even if RDS or a future DB engine had a vulnerability trying to phone home to an attacker IP (`0.0.0.0/0`) or Public Subnet (`10.0.0.0/18`), **both** your Data Route Table (`rtb-03a3eed1987bb6c2d`) AND this NACL Outbound `*` rule block it completely.

---

## Verification & Immediate Next Step

1. Confirm all **6 Outbound rules** (`100`, `110`, `200`, `210`, `300`, `310`) are set to **`Allow`** with exact ports and destination CIDRs.
2. Click **`Save changes`**.
3. Send a screenshot of the saved **`Outbound rules`** tab so we can associate the 3 Data Subnets (`voiceseek-prod-data-2a`, `2b`, `2c`) in **Mini-Step `2.2d`**!
