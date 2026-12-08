# Mini-Step 2.2a: Create Isolated Data Subnet Network ACL (`voiceseek-prod-data-nacl`)

**Step:** Step 2 — Security Groups, NACLs & WAF (`step-02-security-groups-waf`)  
**Mini-Step:** `2.2a`  
**Previous:** [07-create-db-security-group.md](./07-create-db-security-group.md) (`voiceseek-db-sg` — `sg-0b9cabe5954c8ba2b`)  
**Next:** `09-configure-data-nacl-rules-and-subnets.md` (Sub-part `2.2b` — Edit Inbound/Outbound Stateless Rules & Associate the 3 Data Subnets)

---

## Where to Go in the AWS Console

* **Left Sidebar:** In the **VPC** console (from your current `sg-0b9cabe5954c8ba2b` page), look under **`Security`** in the left navigation menu and click **`Network ACLs`**, then click the orange **`Create network ACL`** button in the top-right.
* **Keyboard Shortcut (`Alt+S`):** Press `Alt+S` (`Option+S` on macOS) → type `Network ACLs` → click **Network ACLs (VPC)** → click **`Create network ACL`**.
* **Region Check:** Confirm **`Ohio (us-east-2)`** is selected in the top-right header.

---

## Quick Reference Table (`Create network ACL` Screen)

| # | Exact Console Field Name | Value to Put | Cost Impact | Mutability |
|---|---|---|---|---|
| 1 | **Name - optional** | `voiceseek-prod-data-nacl` | Free | Mutable anytime (tag) |
| 2 | **VPC** | Select `vpc-0fcfda76ad0940eec` (`voiceseek-prod-vpc`) | Free | Immutable |
| 3 | **Tags → Tag 1** *(auto-added by Name)* | Key: `Name` / Value: `voiceseek-prod-data-nacl` | Free | Mutable anytime |
| 4 | **Tags → Tag 2** | Key: `Environment` / Value: `prod` | Free | Mutable anytime |
| 5 | **Tags → Tag 3** | Key: `Project` / Value: `voiceseek` | Free | Mutable anytime |
| 6 | **Tags → Tag 4** | Key: `Tier` / Value: `data` | Free | Mutable anytime |

> [!WARNING]
> **Critical NACL Behavior (Before We Touch Rules & Subnets in `2.2b`):**
> * A brand-new custom Network ACL starts with **DENY ALL** (`Rule *` = Deny) on both Inbound and Outbound!
> * Therefore, **DO NOT associate your subnets yet** on creation—we will add the exact allow rules first in **`2.2b`**, and associate the 3 Data Subnets (`voiceseek-prod-data-2a/2b/2c`) right after, so there is never an accidental blackout window.

---

## Field-by-Field Deep Dive

### 1. Name - optional
* **Exact Value:** `voiceseek-prod-data-nacl`
* **Why We Put That Value:** Clearly distinguishes this custom, locked-down NACL from the VPC's default NACL (which allows all traffic by default and stays attached to Public and Private App subnets).
* **Gotchas / Interview Notes:** Typing a Name here automatically creates the capital-`N` `Name` tag below.

### 2. VPC
* **Exact Value:** `vpc-0fcfda76ad0940eec` (`voiceseek-prod-vpc`)
* **Why We Put That Value:** A Network ACL is VPC-scoped and can only be associated with subnets inside the same VPC.
* **Gotchas / Interview Notes:**
  * **Security Group vs. Network ACL (Top DevOps Interview Question):**
    * **Security Group (`voiceseek-db-sg`):** **Stateful**, attached at the **ENI / instance** level, supports **Allow rules only**, can reference other **Security Group IDs** (`sg-...`).
    * **Network ACL (`voiceseek-prod-data-nacl`):** **Stateless** (you must explicitly allow both Inbound requests AND Outbound ephemeral `1024-65535` return traffic!), attached at the **Subnet** level, evaluates numbered rules from **lowest number to highest** (`100`, `110`, ... down to `*`), supports **both Allow and Deny**, and only understands **IP/CIDR ranges** (never SG IDs).
  * **Why have BOTH?** Defense-in-depth! Even if an engineer accidentally modifies `voiceseek-db-sg` later to allow `0.0.0.0/0` during debugging, the subnet-level Data NACL still blocks any traffic from the Public Subnets or Internet from ever entering the Data Subnets.

### 3–6. Tags
* **Exact Values:**
  * `Name` = `voiceseek-prod-data-nacl` *(pre-filled)*
  * `Environment` = `prod`
  * `Project` = `voiceseek`
  * `Tier` = `data`

---

## Verification & Immediate Next Step

1. Confirm **Name** is `voiceseek-prod-data-nacl` and **VPC** is `vpc-0fcfda76ad0940eec (voiceseek-prod-vpc)`.
2. Click **`Create network ACL`**.
3. Send a screenshot of the created Network ACL page so we can move to **Mini-Step `2.2b`**: adding the stateless Inbound/Outbound rules and associating `voiceseek-prod-data-2a/2b/2c`!
