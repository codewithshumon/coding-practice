# Mini-Step 2.1f: Create RDS Proxy Security Group (`voiceseek-rds-proxy-sg`)

**Step:** Step 2 — Security Groups, NACLs & WAF (`step-02-security-groups-waf`)  
**Mini-Step:** `2.1f`  
**Previous:** [05-create-dialer-security-group.md](./05-create-dialer-security-group.md) (`voiceseek-dialer-sg` — `sg-02ae6cbef7145be1c`)  
**Next:** `07-create-db-security-group.md` (`voiceseek-db-sg`)

---

## Where to Go in the AWS Console

* **Left Sidebar:** In the **VPC** console (from your current `sg-02ae6cbef7145be1c` page), click **`Security` → `Security groups`** in the left navigation menu, then click the orange **`Create security group`** button in the top-right.
* **Keyboard Shortcut (`Alt+S`):** Press `Alt+S` (`Option+S` on macOS) → type `Security groups` → click **Security groups (VPC)** → click **`Create security group`**.
* **Region Check:** Confirm **`Ohio (us-east-2)`** is selected in the top-right header.

---

## Quick Reference Table

| # | Exact Console Field Name | Value to Put | Cost Impact | Mutability |
|---|---|---|---|---|
| 1 | **Security group name** | `voiceseek-rds-proxy-sg` | Free | Immutable (must recreate to rename) |
| 2 | **Description** | `Allow PostgreSQL 5432 from backend and dialer EC2 tiers only` | Free | Immutable (must recreate to change) |
| 3 | **VPC** | Click **`×`** to remove Default VPC, then select `vpc-0fcfda76ad0940eec` (`voiceseek-prod-vpc`) | Free | Immutable |
| 4 | **Inbound rules → Rule 1 → Type** | `PostgreSQL` (auto-fills `TCP` / `5432`) | Free | Mutable anytime |
| 5 | **Inbound rules → Rule 1 → Source** | `Custom` → select `sg-059f3405bc4294f68` (`voiceseek-backend-sg`) | Free | Mutable anytime |
| 6 | **Inbound rules → Rule 1 → Description** | `Allow Postgres 5432 from Backend EC2` | Free | Mutable anytime |
| 7 | **Inbound rules → Rule 2 → Type** | `PostgreSQL` (auto-fills `TCP` / `5432`) | Free | Mutable anytime |
| 8 | **Inbound rules → Rule 2 → Source** | `Custom` → select `sg-02ae6cbef7145be1c` (`voiceseek-dialer-sg`) | Free | Mutable anytime |
| 9 | **Inbound rules → Rule 2 → Description** | `Allow Postgres 5432 from Dialer EC2` | Free | Mutable anytime |
| 10 | **Outbound rules → Rule 1** | Keep default: **`All traffic`** / `All` / `0.0.0.0/0` | Free | Mutable anytime |
| 11 | **Tags → Tag 1** | Key: `Name` (capital **`N`**) / Value: `voiceseek-rds-proxy-sg` | Free | Mutable anytime |
| 12 | **Tags → Tag 2** | Key: `Environment` / Value: `prod` | Free | Mutable anytime |
| 13 | **Tags → Tag 3** | Key: `Project` / Value: `voiceseek` | Free | Mutable anytime |
| 14 | **Tags → Tag 4** | Key: `Tier` / Value: `data` | Free | Mutable anytime |

> [!WARNING]
> **Three Console Traps to Watch Out For:**
> 1. **Remove the pre-selected Default VPC (`×`)** before selecting `vpc-0fcfda76ad0940eec` (`voiceseek-prod-vpc`).
> 2. **Put BOTH `PostgreSQL` (`5432`) rules under `Inbound rules`**, NOT `Outbound rules`! And do **NOT** add `voiceseek-frontend-sg` — Next.js SSR frontend must never hold direct database credentials or network access.
> 3. **Use capital `N` in `Name`** (`Name = voiceseek-rds-proxy-sg`).

---

## Field-by-Field Deep Dive

### 1. Security group name
* **Exact Value:** `voiceseek-rds-proxy-sg`
* **Why We Put That Value:** Identifies the dedicated Security Group attached to **AWS RDS Proxy** (created in Step 4). Separating `voiceseek-rds-proxy-sg` from `voiceseek-db-sg` creates a clean two-hop database perimeter: `App EC2` → `RDS Proxy` → `RDS PostgreSQL`.
* **Gotchas / Interview Notes:** Security Group names are **immutable** after creation.

### 2. Description
* **Exact Value:** `Allow PostgreSQL 5432 from backend and dialer EC2 tiers only`
* **Why We Put That Value:** Documents least-privilege database proxy access—only the Node.js Backend (`voiceseek-backend-sg`) and Go Dialer (`voiceseek-dialer-sg`) are authorized to open pooled PostgreSQL connections.
* **Gotchas / Interview Notes:** Mandatory and **immutable** after creation.

### 3. VPC
* **Exact Value:** `vpc-0fcfda76ad0940eec` (`voiceseek-prod-vpc`)
* **Why We Put That Value:** Cross-SG references (`sg-...`) only resolve inside the same VPC.
* **Gotchas / Interview Notes:** Clear the auto-filled Default VPC (`×`) first so `sg-059f3405bc4294f68` and `sg-02ae6cbef7145be1c` appear in the Source dropdown.

### 4–9. Inbound rules (2 Rules: Backend + Dialer)
* **Rule 1 Exact Values:**
  * **Type:** `PostgreSQL` (automatically locks Protocol = `TCP`, Port range = `5432`)
  * **Source:** `Custom` → `sg-059f3405bc4294f68` (`voiceseek-backend-sg`)
  * **Description:** `Allow Postgres 5432 from Backend EC2`
* **Rule 2 Exact Values:**
  * **Type:** `PostgreSQL` (`TCP`, `5432`)
  * **Source:** `Custom` → `sg-02ae6cbef7145be1c` (`voiceseek-dialer-sg`)
  * **Description:** `Allow Postgres 5432 from Dialer EC2`
* **Why We Put That Value:**
  * **Why RDS Proxy in production?** When EC2 Auto Scaling Groups burst (e.g., from 2 to 20 Backend/Dialer instances during high call volume), each process normally opens dozens of idle PostgreSQL connections—quickly exhausting RDS `max_connections`. RDS Proxy pools and multiplexes thousands of app connections into a small, healthy pool of DB connections and reduces Multi-AZ failover downtime from ~60s to ~5–15s.
  * **Why exclude `voiceseek-frontend-sg`?** Strict 3-tier isolation: the public-facing Next.js Frontend calls the Backend API over HTTP (`:4000`), never the database directly. If an XSS/SSRF bug hits Frontend, attackers still have zero L4 path to PostgreSQL.
* **Gotchas / Interview Notes:**
  * Choosing **`PostgreSQL`** from the **Type** dropdown saves typing `Custom TCP` + `5432` and is functionally identical (`TCP 5432`).
  * AWS allows adding two separate rules for the same port (`5432`) with two different source Security Groups (`sg-059f3405bc4294f68` and `sg-02ae6cbef7145be1c`). Each rule counts as 1 permission entry (2 Inbound permission entries total).

### 10. Outbound rules
* **Exact Value:** Keep default **`All traffic`** | Protocol **`All`** | Port range **`All`** | Destination **`0.0.0.0/0`**
* **Why We Put That Value:** RDS Proxy needs outbound access to:
  * **RDS PostgreSQL (`5432`)** inside `voiceseek-db-sg`
  * **AWS Secrets Manager & KMS (`443`)** (via your PrivateLink endpoints) to fetch/decrypt database credentials dynamically without hardcoding passwords in EC2 apps
  * **CloudWatch Logs (`443`)** if proxy query/connection logging is enabled
* **Gotchas / Interview Notes:** Leaving default Outbound `All traffic 0.0.0.0/0` is standard and avoids breaking RDS Proxy's internal AWS control-plane/Secrets Manager communication.

### 11–14. Tags
* **Exact Values:**
  * `Name` = `voiceseek-rds-proxy-sg` (capital **`N`**!)
  * `Environment` = `prod`
  * `Project` = `voiceseek`
  * `Tier` = `data`

---

## Verification & Immediate Next Step

1. Before clicking **`Create security group`**, double-check:
   * VPC is `vpc-0fcfda76ad0940eec (voiceseek-prod-vpc)`
   * **Inbound rules** has **2 rules** on **`PostgreSQL` (`5432`)**:
     * Rule 1: `sg-059f3405bc4294f68` (`voiceseek-backend-sg`)
     * Rule 2: `sg-02ae6cbef7145be1c` (`voiceseek-dialer-sg`)
   * **Outbound rules** has the default `All traffic | 0.0.0.0/0`
   * **Tags** uses capital **`Name`** = `voiceseek-rds-proxy-sg`
2. Click **`Create security group`**.
3. Verify the confirmation banner shows **`voiceseek-rds-proxy-sg`** with **2 Inbound permission entries** and **1 Outbound permission entry**, then share a screenshot to proceed to **Mini-Step `2.1g`: Create `voiceseek-db-sg`** (our final Security Group!).
