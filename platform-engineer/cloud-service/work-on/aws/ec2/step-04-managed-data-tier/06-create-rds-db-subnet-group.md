# Mini-Step 4.2a: Create RDS DB Subnet Group (`voiceseek-prod-db-subnet-group`, `$0.00` FREE)

**Step:** Step 4 — Managed Production Data Tier (`step-04-managed-data-tier`)  
**Mini-Step:** `4.2a`  
**Previous:** [05-deploy-artifacts-s3-lifecycle.md](./05-deploy-artifacts-s3-lifecycle.md) (`voiceseek-prod-deploy-artifacts-043699392309` Lifecycle Rule)  
**Next:** `07-create-elasticache-subnet-group.md` (`voiceseek-prod-cache-subnet-group` — `$0.00` FREE)

---

## Where to Go in the AWS Console

* First, scroll down and click **`Create rule`** on your current S3 Lifecycle screen to save `voiceseek-expire-old-deploy-builds`.
* **Keyboard Shortcut (`Alt+S`):** Press `Alt+S` (`Option+S` on macOS) → type `RDS` → click **RDS**.
* **Region Check:** Confirm **`Ohio (us-east-2)`** is selected in the top-right header! *(Remember: S3 switched the header to `Global` — check `us-east-2` right away in RDS!)*
* **Left Sidebar:** Click **`Subnet groups`**, then click **`Create DB subnet group`**.

---

## Quick Reference Table (`RDS → Create DB subnet group`)

| # | Exact Console Field Name | Value to Put | Cost Impact | Mutability |
|---|---|---|---|---|
| 1 | **Name** | `voiceseek-prod-db-subnet-group` | **`$0.00` FREE** | **Immutable** (lowercase alphanumeric & hyphens only) |
| 2 | **Description** | `Isolated Multi-AZ Data Subnets (2a, 2b, 2c) for VoiceSeek RDS PostgreSQL and RDS Proxy` | Free | Mutable anytime |
| 3 | **VPC** | Select **`vpc-0fcfda76ad0940eec`** (`voiceseek-prod-vpc`) | Free | **Immutable** |
| 4 | **Add subnets → Availability Zones** | Check **`us-east-2a`**, **`us-east-2b`**, **`us-east-2c`** | Free | Mutable anytime |
| 5 | **Add subnets → Subnets** | Check **ONLY the 3 Data Subnets**: `subnet-04dfe9d7b0583d601` (`10.0.160.0/21`), `subnet-084636d4c442ee0a0` (`10.0.168.0/21`), `subnet-0a2bd369b8b84563d` (`10.0.176.0/21`) | Free | Mutable anytime |
| 6 | **Tags** *(if shown)* | `Name = voiceseek-prod-db-subnet-group`, `Environment = prod`, `Project = voiceseek`, `Tier = data` | Free | Mutable anytime |

> [!CAUTION]
> **Triple-Check Subnet CIDRs Before Clicking Create!**
> * AWS lists ALL 9 subnets in the VPC once you select `us-east-2a/2b/2c`!
> * **DO NOT** check `10.0.0.0/20`, `10.0.16.0/20`, `10.0.32.0/20` (Public!) or `10.0.64.0/19`, `10.0.96.0/19`, `10.0.128.0/19` (Private App!).
> * **ONLY** check **`10.0.160.0/21`**, **`10.0.168.0/21`**, and **`10.0.176.0/21`**!

---

## Field-by-Field Deep Dive

### 1. What Is a DB Subnet Group and Why Do We Need All 3 AZs?
* A **DB Subnet Group** tells Amazon RDS and RDS Proxy **which subnets** (and which Availability Zones) they are allowed to place database ENIs inside.
* AWS requires at least **2 AZs** to enable **Multi-AZ** standby failover. Including all **3 Isolated Data Subnets** (`2a`, `2b`, `2c`):
  * Places your Primary & Standby RDS instances in `us-east-2a` and `us-east-2b` (`voiceseek-prod-data-2a` / `2b`).
  * Allows placing an async **Read Replica** in `us-east-2c` (`voiceseek-prod-data-2c`) for analytics/reporting.
  * Ensures every DB node inherits both `voiceseek-prod-data-rt` (`0` internet route) and `voiceseek-prod-data-nacl` (`acl-022d71b3c353823e8`)!

### 2. Why Match by CIDR (`10.0.160.0/21`, `10.0.168.0/21`, `10.0.176.0/21`) in RDS Console?
* The RDS `Create DB subnet group` checkbox table shows **Subnet ID** and **CIDR** (it often hides the `Name` tag!). Memorizing `160`, `168`, `176` makes selecting the exact 3 Data Subnets foolproof!

---

## Verification & Immediate Next Step

1. Verify `VPC = vpc-0fcfda76ad0940eec`, **3 AZs** (`2a`, `2b`, `2c`), and **ONLY the 3 Data Subnets** (`10.0.160.0/21`, `10.0.168.0/21`, `10.0.176.0/21`) are selected.
2. Click **`Create`**.
3. Send a screenshot of **`voiceseek-prod-db-subnet-group`** created — next (`4.2b`) is the free **ElastiCache Subnet Group**, and then we check cost options before launching RDS Multi-AZ + RDS Proxy + ElastiCache!
