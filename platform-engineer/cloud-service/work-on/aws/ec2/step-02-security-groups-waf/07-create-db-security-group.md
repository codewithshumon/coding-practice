# Mini-Step 2.1g: Create Database & Cache Security Group (`voiceseek-db-sg`)

**Step:** Step 2 — Security Groups, NACLs & WAF (`step-02-security-groups-waf`)  
**Mini-Step:** `2.1g`  
**Previous:** [06-create-rds-proxy-security-group.md](./06-create-rds-proxy-security-group.md) (`voiceseek-rds-proxy-sg` — `sg-02d2b89ba4a2ac1c9`)  
**Next:** `08-configure-data-subnet-nacl.md` (Sub-part `2.2` — Isolated Data Subnet Network ACL)

---

## Where to Go in the AWS Console

* **Current Screen:** You are already on **`VPC → Security Groups`** — simply click the dark **`Create security group`** button in the top-right corner!
* **Keyboard Shortcut (`Alt+S`):** Press `Alt+S` (`Option+S` on macOS) → type `Security groups` → click **Security groups (VPC)** → click **`Create security group`**.
* **Region Check:** Confirm **`Ohio (us-east-2)`** is selected in the top-right header.

---

## Quick Reference Table

| # | Exact Console Field Name | Value to Put | Cost Impact | Mutability |
|---|---|---|---|---|
| 1 | **Security group name** | `voiceseek-db-sg` | Free | Immutable (must recreate to rename) |
| 2 | **Description** | `Allow PostgreSQL 5432 and Redis 6379 from authorized tiers only` | Free | Immutable (must recreate to change) |
| 3 | **VPC** | Click **`×`** to remove Default VPC, then select `vpc-0fcfda76ad0940eec` (`voiceseek-prod-vpc`) | Free | Immutable |
| 4 | **Inbound → Rule 1** | **Type:** `PostgreSQL` (`5432`) \| **Source:** `Custom` → `sg-02d2b89ba4a2ac1c9` (`voiceseek-rds-proxy-sg`) \| **Desc:** `Allow Postgres from RDS Proxy` | Free | Mutable anytime |
| 5 | **Inbound → Rule 2** | **Type:** `PostgreSQL` (`5432`) \| **Source:** `Custom` → `sg-059f3405bc4294f68` (`voiceseek-backend-sg`) \| **Desc:** `Allow Postgres from Backend EC2` | Free | Mutable anytime |
| 6 | **Inbound → Rule 3** | **Type:** `PostgreSQL` (`5432`) \| **Source:** `Custom` → `sg-02ae6cbef7145be1c` (`voiceseek-dialer-sg`) \| **Desc:** `Allow Postgres from Dialer EC2` | Free | Mutable anytime |
| 7 | **Inbound → Rule 4** | **Type:** `Custom TCP` \| **Port range:** `6379` \| **Source:** `Custom` → `sg-059f3405bc4294f68` (`voiceseek-backend-sg`) \| **Desc:** `Allow Redis from Backend EC2` | Free | Mutable anytime |
| 8 | **Inbound → Rule 5** | **Type:** `Custom TCP` \| **Port range:** `6379` \| **Source:** `Custom` → `sg-02ae6cbef7145be1c` (`voiceseek-dialer-sg`) \| **Desc:** `Allow Redis from Dialer EC2` | Free | Mutable anytime |
| 9 | **Outbound rules → Rule 1** | Keep default: **`All traffic`** / `All` / `0.0.0.0/0` | Free | Mutable anytime |
| 10 | **Tags → Tag 1** | Key: `Name` (capital **`N`**) / Value: `voiceseek-db-sg` | Free | Mutable anytime |
| 11 | **Tags → Tag 2** | Key: `Environment` / Value: `prod` | Free | Mutable anytime |
| 12 | **Tags → Tag 3** | Key: `Project` / Value: `voiceseek` | Free | Mutable anytime |
| 13 | **Tags → Tag 4** | Key: `Tier` / Value: `data` | Free | Mutable anytime |

> [!WARNING]
> **Three Console Traps to Watch Out For:**
> 1. **Remove the pre-selected Default VPC (`×`)** before selecting `vpc-0fcfda76ad0940eec` (`voiceseek-prod-vpc`).
> 2. **Put ALL 5 rules under `Inbound rules`**, NOT `Outbound rules`! Double-check you have **3 `PostgreSQL` (`5432`) rules** and **2 `Custom TCP` (`6379`) rules** (`5 Permission entries` total).
> 3. **Never allow `0.0.0.0/0`, `10.0.0.0/16`, or `voiceseek-frontend-sg`** in `voiceseek-db-sg`.

---

## Field-by-Field Deep Dive

### 1. Security group name
* **Exact Value:** `voiceseek-db-sg`
* **Why We Put That Value:** Guards the deepest crown-jewel layer in VoiceSeek (`RDS PostgreSQL` + `ElastiCache Redis`) placed inside your isolated `data` subnets (`10.0.160.0/21`–`10.0.176.0/21`).
* **Gotchas / Interview Notes:** In ultra-strict compliance teams, people sometimes split `voiceseek-rds-sg` and `voiceseek-redis-sg`; using one unified `voiceseek-db-sg` with separate port rules (`5432` vs `6379`) keeps SG-per-ENI quotas lean while still enforcing strict port + SG filtering.

### 2. Description
* **Exact Value:** `Allow PostgreSQL 5432 and Redis 6379 from authorized tiers only`
* **Why We Put That Value:** States exact allowed database/cache ports and emphasizes SG-scoped access.
* **Gotchas / Interview Notes:** Immutable after creation.

### 3. VPC
* **Exact Value:** `vpc-0fcfda76ad0940eec` (`voiceseek-prod-vpc`)
* **Why We Put That Value:** Required so `sg-02d2b89ba4a2ac1c9`, `sg-059f3405bc4294f68`, and `sg-02ae6cbef7145be1c` resolve inside the Source selector.
* **Gotchas / Interview Notes:** Remove the Default VPC (`×`) first.

### 4–8. Inbound rules (5 Rules Total)
* **Rules 1–3 (`PostgreSQL` / `TCP 5432`):**
  1. `sg-02d2b89ba4a2ac1c9` (`voiceseek-rds-proxy-sg`) — normal runtime pooled app traffic from RDS Proxy to PostgreSQL.
  2. `sg-059f3405bc4294f68` (`voiceseek-backend-sg`) — allows Backend EC2 / SSM migration jobs (e.g., Prisma/Knex DDL migrations or `pg_dump`) to connect directly when needed without going through the proxy.
  3. `sg-02ae6cbef7145be1c` (`voiceseek-dialer-sg`) — allows Dialer EC2 direct PostgreSQL access if needed.
* **Rules 4–5 (`Custom TCP 6379` — Redis):**
  4. `sg-059f3405bc4294f68` (`voiceseek-backend-sg`) — NestJS cache, rate limits, BullMQ queues, WebSocket pub/sub.
  5. `sg-02ae6cbef7145be1c` (`voiceseek-dialer-sg`) — Go Dialer concurrent-call state, distributed locks, campaign queues.
* **Why We Put That Value:**
  * Neither the public internet, nor the ALBs, nor `voiceseek-frontend-sg`, nor `voiceseek-rds-proxy-sg` (on `6379`) can touch your databases or Redis.
  * **Interview Note:** Why doesn't `voiceseek-db-sg` need port `22`? RDS and ElastiCache are **AWS managed services** — AWS blocks SSH to managed database hosts automatically, and RDS doesn't even expose an OS shell.

### 9. Outbound rules
* **Exact Value:** Keep default **`All traffic`** | Protocol **`All`** | Port range **`All`** | Destination **`0.0.0.0/0`**
* **Why We Put That Value:** Managed RDS/ElastiCache instances sit in isolated `data-rt` subnets with **no NAT Gateway or IGW route**, so they physically cannot reach the internet anyway; leaving default Outbound matches AWS defaults while response traffic to authorized inbound connections is allowed statefully.

### 10–13. Tags
* **Exact Values:**
  * `Name` = `voiceseek-db-sg` (capital **`N`**!)
  * `Environment` = `prod`
  * `Project` = `voiceseek`
  * `Tier` = `data`

---

## Verification & Immediate Next Step

1. Before clicking **`Create security group`**, verify:
   * VPC is `vpc-0fcfda76ad0940eec (voiceseek-prod-vpc)`
   * **Inbound rules** shows **5 rules** (`3 × PostgreSQL 5432` + `2 × Custom TCP 6379`)
   * **Outbound rules** has `All traffic | 0.0.0.0/0`
   * **Tags** uses capital **`Name`** = `voiceseek-db-sg`
2. Click **`Create security group`**.
3. Verify the confirmation banner shows **`voiceseek-db-sg`** with **5 Inbound permission entries** and **1 Outbound permission entry**, then send a screenshot!
4. Next up after this: **Sub-part `2.2` — Configure Isolated Data Subnet Network ACL (`08-configure-data-subnet-nacl.md`)** for stateless defense-in-depth!
