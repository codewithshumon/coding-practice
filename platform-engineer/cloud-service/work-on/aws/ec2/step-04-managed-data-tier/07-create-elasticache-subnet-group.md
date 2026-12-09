# Mini-Step 4.2b: Create ElastiCache Subnet Group (`voiceseek-prod-cache-subnet-group`, `$0.00` FREE)

**Step:** Step 4 — Managed Production Data Tier (`step-04-managed-data-tier`)  
**Mini-Step:** `4.2b`  
**Previous:** [06-create-rds-db-subnet-group.md](./06-create-rds-db-subnet-group.md) (`voiceseek-prod-db-subnet-group`)  
**Next:** `08-create-rds-postgresql-multi-az.md` (Launch Amazon RDS PostgreSQL 16+ Multi-AZ Instance)

---

## Where to Go in the AWS Console

1. First, click the black **`Create`** button on your current RDS **`Create DB subnet group`** screen to save **`voiceseek-prod-db-subnet-group`**.
2. **Keyboard Shortcut (`Alt+S`):** Press `Alt+S` (`Option+S` on macOS) → type `ElastiCache` → click **ElastiCache**.
3. **Region Check:** Confirm **`Ohio (us-east-2)`** is selected in the top-right header.
4. **Left Sidebar:** Under **Resources** (or **Network**), click **`Subnet groups`**, then click the orange **`Create subnet group`** button.

---

## Quick Reference Table (`ElastiCache → Create subnet group`)

| # | Exact Console Field Name | Value to Put | Cost Impact | Mutability |
|---|---|---|---|---|
| 1 | **Name** | `voiceseek-prod-cache-subnet-group` | **`$0.00` FREE** | **Immutable** |
| 2 | **Description** | `Isolated Multi-AZ Data Subnets (2a, 2b, 2c) for VoiceSeek ElastiCache Valkey/Redis` | Free | Mutable anytime |
| 3 | **VPC ID** | Select **`vpc-0fcfda76ad0940eec`** (`voiceseek-prod-vpc`) | Free | **Immutable** |
| 4 | **Subnets** | Check **ONLY the 3 Data Subnets**: `subnet-04dfe9d7b0583d601` (`10.0.160.0/21`), `subnet-084636d4c442ee0a0` (`10.0.168.0/21`), `subnet-0a2bd369b8b84563d` (`10.0.176.0/21`) | Free | Mutable anytime |
| 5 | **Tags** *(optional)* | `Name = voiceseek-prod-cache-subnet-group`, `Environment = prod`, `Project = voiceseek`, `Tier = data` | Free | Mutable anytime |

> [!CAUTION]
> **Only Check the 3 `data-*` Subnets (`160`, `168`, `176`)!**  
> ElastiCache defaults to **checking ALL subnets** or listing all 9 VPC subnets. Do NOT include Public (`10.0.0–32`) or Private App (`10.0.64–128`) subnets!

---

## Field-by-Field Deep Dive

### 1. Why Does ElastiCache Need Its Own Subnet Group Separate From RDS?
* AWS RDS and AWS ElastiCache are two completely separate control planes, each requiring its own **Subnet Group** resource pointing to your 3 **Isolated Data Subnets** (`data-2a`, `data-2b`, `data-2c`).
* When we launch your **Multi-AZ Valkey/Redis Replication Group** (`1 Primary + 1 Replica`), ElastiCache automatically places the Primary in e.g. `us-east-2a` and the Replica in `us-east-2b`, protected by `voiceseek-db-sg` (`TCP 6379` from Backend & Dialer) and `voiceseek-prod-data-nacl` (`acl-022d71b3c353823e8`).

---

## Verification & Immediate Next Step

1. Verify `VPC ID = vpc-0fcfda76ad0940eec` and **ONLY 3 Data Subnets** (`10.0.160.0/21`, `10.0.168.0/21`, `10.0.176.0/21`) are selected.
2. Click **`Create`**.
3. Send a screenshot of **`voiceseek-prod-cache-subnet-group`** created — next (`4.3`) we review exact sizing/cost options and launch **Amazon RDS PostgreSQL Multi-AZ**!
