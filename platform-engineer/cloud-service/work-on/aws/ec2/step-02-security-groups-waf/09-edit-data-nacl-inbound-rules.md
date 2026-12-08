# Mini-Step 2.2b: Configure Stateless Inbound Rules on `voiceseek-prod-data-nacl`

**Step:** Step 2 — Security Groups, NACLs & WAF (`step-02-security-groups-waf`)  
**Mini-Step:** `2.2b`  
**Previous:** [08-create-data-subnet-nacl.md](./08-create-data-subnet-nacl.md) (`voiceseek-prod-data-nacl` — `acl-022d71b3c353823e8`)  
**Next:** `10-edit-data-nacl-outbound-rules.md` (Sub-part `2.2c` — Edit Outbound Rules on `acl-022d71b3c353823e8`)

---

## Where to Go in the AWS Console

1. On your current **`VPC → Network ACLs`** screen, click the Network ACL ID **`acl-022d71b3c353823e8`** (`voiceseek-prod-data-nacl`).
2. Click the **`Inbound rules`** tab, then click the **`Edit inbound rules`** button on the right.
3. Click **`Add new rule`** for each of the **8 rules** below.
4. **Region Check:** Confirm **`Ohio (us-east-2)`** is selected in the top-right header.

---

## Quick Reference Table (`Edit inbound rules` Screen)

| Rule # | Type | Protocol | Port range | Source | Allow/Deny | Purpose |
|---|---|---|---|---|---|---|
| **100** | `PostgreSQL (5432)` | `TCP (6)` | `5432` | `10.0.64.0/18` | **Allow** | Private App `2a` + `2b` → RDS / RDS Proxy |
| **110** | `PostgreSQL (5432)` | `TCP (6)` | `5432` | `10.0.128.0/19` | **Allow** | Private App `2c` → RDS / RDS Proxy |
| **120** | `Custom TCP` | `TCP (6)` | `6379` | `10.0.64.0/18` | **Allow** | Private App `2a` + `2b` → ElastiCache Redis |
| **130** | `Custom TCP` | `TCP (6)` | `6379` | `10.0.128.0/19` | **Allow** | Private App `2c` → ElastiCache Redis |
| **200** | `All Traffic` | `All` | `All` | `10.0.160.0/20` | **Allow** | Data `2a` + `2b` internal (RDS Proxy ↔ RDS, Multi-AZ sync, Redis) |
| **210** | `All Traffic` | `All` | `All` | `10.0.176.0/21` | **Allow** | Data `2c` internal (Read Replica, Multi-AZ, Redis cluster sync) |
| **300** | `Custom TCP` | `TCP (6)` | `1024-65535` | `10.0.64.0/18` | **Allow** | Ephemeral return packets from PrivateLink `443` in `2a` + `2b` |
| **310** | `Custom TCP` | `TCP (6)` | `1024-65535` | `10.0.128.0/19` | **Allow** | Ephemeral return packets from PrivateLink `443` in `2c` |
| **`*`** *(built-in)* | `All Traffic` | `All` | `All` | `0.0.0.0/0` | **Deny** | Implicit catch-all: blocks Public Subnets (`10.0.0.0/18`) & Internet |

> [!IMPORTANT]
> **Notice why BOTH `10.0.64.0/18` AND `10.0.128.0/19` are required:**
> * `voiceseek-prod-private-app-2a` = `10.0.64.0/19` (`10.0.64.0`–`10.0.95.255`)
> * `voiceseek-prod-private-app-2b` = `10.0.96.0/19` (`10.0.96.0`–`10.0.127.255`)
> * Together `2a + 2b` form **`10.0.64.0/18`** (`10.0.64.0`–`10.0.127.255`).
> * `voiceseek-prod-private-app-2c` = **`10.0.128.0/19`** (`10.0.128.0`–`10.0.159.255`).
> * If we only wrote `10.0.64.0/18`, any Backend or Dialer EC2 instance running in **`us-east-2c`** would be **silently dropped** from reaching PostgreSQL and Redis!

---

## Field-by-Field Deep Dive

### 1. Rule number (`100`, `110`, `120`, `130`, `200`, `210`, `300`, `310`)
* **Why leave gaps of `10` / `100`?**
  * AWS evaluates NACL rules strictly in **ascending numerical order** (lowest number first, stopping at the first match).
  * Leaving gaps (`100`, `110`, `120`...) lets you insert an emergency **`DENY`** rule at e.g. `Rule 50` above an `ALLOW` rule without renumbering the entire table!
* **Gotchas / Interview Notes:** Valid rule numbers are `1`–`32766`. Rule `*` cannot be edited or deleted.

### 2. Rules `100–130` (`PostgreSQL 5432` & `Redis 6379` from Private App Subnets)
* **Exact CIDRs:** `10.0.64.0/18` (`2a` + `2b`) and `10.0.128.0/19` (`2c`)
* **Why We Put Those Values:**
  * Only your **Private App** subnets can initiate inbound database (`5432`) and cache (`6379`) connections into the Data tier.
  * **Public Subnets (`10.0.0.0/20`, `10.0.16.0/20`, `10.0.32.0/20`)** and the **Internet (`0.0.0.0/0`)** fall through to Rule `*` and are **explicitly dropped at the subnet perimeter**.
  * Aggregating `2a` + `2b` into `/18` keeps total rules compact — critical because AWS enforces a **default limit of 20 Inbound rules and 20 Outbound rules per NACL**.

### 3. Rules `200–210` (`All Traffic` from Data Subnets `10.0.160.0/20` & `10.0.176.0/21`)
* **Exact CIDRs:**
  * `10.0.160.0/20` = exact union of `voiceseek-prod-data-2a` (`10.0.160.0/21`) + `voiceseek-prod-data-2b` (`10.0.168.0/21`)
  * `10.0.176.0/21` = `voiceseek-prod-data-2c`
* **Why We Put Those Values:**
  * Allows inter-AZ replication inside the Data tier: RDS Multi-AZ synchronous replication (`2a` ↔ `2b`), Read Replica streaming (`2c`), ElastiCache Redis cluster gossip/replication, and RDS Proxy ↔ RDS PostgreSQL connections.

### 4. Rules `300–310` (`Custom TCP 1024-65535` from Private App Subnets)
* **Exact Port range:** `1024-65535`
* **Why We Need This (Classic Stateless NACL Trap!):**
  * When **RDS Proxy** (sitting in Data subnets) connects **Outbound** on port `443` to your **Secrets Manager / KMS Interface Endpoints** (sitting in Private App subnets `10.0.64.0/18` & `10.0.128.0/19`), the **reply packets** come back **Inbound** to RDS Proxy on a random **ephemeral TCP port (`1024–65535`)**.
  * Because NACLs are **stateless**, omitting Rules `300–310` would cause RDS Proxy to hang/timeout when fetching DB passwords from Secrets Manager!

---

## Verification & Immediate Next Step

1. Verify all **8 Inbound rules** (`100`, `110`, `120`, `130`, `200`, `210`, `300`, `310`) are set to **`Allow`** with exact CIDRs and ports.
2. Click **`Save changes`**.
3. Send a screenshot of the saved **`Inbound rules`** tab so we can configure **`Outbound rules` (`Mini-Step 2.2c`)** next before attaching your 3 Data Subnets!
