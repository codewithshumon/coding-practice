# Mini-Step 4.3: Create Amazon RDS PostgreSQL Multi-AZ Instance (`voiceseek-prod-db`)

**Step:** Step 4 — Managed Production Data Tier (`step-04-managed-data-tier`)  
**Mini-Step:** `4.3`  
**Previous:** [07-create-elasticache-subnet-group.md](./07-create-elasticache-subnet-group.md) (`voiceseek-prod-cache-subnet-group`)  
**Next:** `09-create-rds-db-secret-and-rotation.md` (`voiceseek/prod/db` in Secrets Manager with Automatic Rotation)

---

## Where to Go in the AWS Console

1. First, click **`Create`** on your current ElastiCache **`Create subnet group`** screen to save **`voiceseek-prod-cache-subnet-group`**.
2. **Keyboard Shortcut (`Alt+S`):** Press `Alt+S` (`Option+S` on macOS) → type `RDS` → click **RDS**.
3. **Region Check:** Confirm **`Ohio (us-east-2)`** is selected in the top-right header.
4. **Left Sidebar:** Click **`Databases`** → click the orange **`Create database`** button.

---

## Quick Reference Table (`RDS → Create database`)

> [!NOTE]
> **AWS Free Plan Account Restriction (2025/2026 Free Plan Console):**
> * If your AWS account is on the **AWS Free Plan** (`$100+` credit sandbox), AWS greys out the **`Production`** / **`Dev/Test`** templates and **`Multi-AZ`** options to protect you from surprise bills — only **`Free tier` (`Single-AZ DB instance`, `db.t4g.micro` / `db.t3.micro`, `20 GiB`)** is selectable unless you upgrade to a Paid Plan.
> * **Learning Strategy:** On a Free Plan account, keep **`Full configuration` + `Free tier`** (do NOT upgrade your plan just for lab practice!) and apply **every** production hardening setting unlocked below (`voiceseek-prod-vpc`, `voiceseek-prod-db-subnet-group`, `Public access: No`, `voiceseek-db-sg`, `PostgreSQL 16.x`, `voiceseek-prod-kms` encryption, `Initial database name: voiceseek`, `Log exports`, `Deletion protection`). Note in interviews that real production runs **`Multi-AZ DB instance`**!

| Section | Exact Console Field Name | Value to Put | Cost Impact | Mutability |
|---|---|---|---|---|
| **Creation method** | **Choose a database creation method** | **`Full configuration`** *(or `Standard create`)* | — | — |
| **Engine options** | **Engine type / Version** | **`PostgreSQL`** \| **`PostgreSQL 16.x`** (latest 16.x) | License-included | Minor/Major upgradable |
| **Templates** | **Templates** | **`Production`** *(or **`Free tier`** if `Production` is locked on AWS Free Plan)* | — | — |
| **Availability** | **Deployment options** | **`Multi-AZ DB instance`** *(or **`Single-AZ`** if locked on AWS Free Plan)* | `2×` on Multi-AZ / `$0` Free Plan | Mutable anytime (Paid plan) |
| **Settings** | **DB instance identifier** | `voiceseek-prod-db` | — | Renameable |
| **Settings** | **Master username** | `voiceseek_admin` | — | **Immutable** |
| **Settings** | **Credentials management** | **`Self managed`** *(enter a strong practice password; we store & rotate it in `voiceseek/prod/db` right after!)* | `$0` | Password mutable anytime |
| **Instance config** | **DB instance class** | **Burstable classes (`db.t*`)** → **`db.t4g.small`** *(2 vCPU, 2 GiB RAM; supports Performance Insights!)* | `~$0.064/hr` Multi-AZ (`~$1.54/day` from credits; can Stop up to 7d) | Mutable anytime |
| **Storage** | **Storage type / Allocated** | **`General Purpose SSD (gp3)`** \| **`20` GiB** \| Autoscaling **`ON`** (Max **`1000` GiB**) | `~$0.23/GB/mo` Multi-AZ (`~$4.60/mo` for 20 GiB) | Can increase, never decrease |
| **Connectivity** | **VPC / DB subnet group** | **`voiceseek-prod-vpc`** (`vpc-0fcfda76ad0940eec`) \| **`voiceseek-prod-db-subnet-group`** | — | VPC immutable |
| **Connectivity** | **Public access** | **`No`** *(NEVER `Yes` in production!)* | — | Mutable anytime |
| **Connectivity** | **VPC security group** | **`Choose existing`** → remove `default`, select **`voiceseek-db-sg`** (`sg-0b9cabe5954c8ba2b`) | Free | Mutable anytime |
| **Auth** | **Database authentication** | **`Password and IAM database authentication`** | Free | Mutable anytime |
| **Monitoring** | **Database / Performance Insights** | **`Standard`** (`7 days` retention = **FREE**; KMS key: **`voiceseek-prod-kms`**) | **`$0.00`** (7-day free tier) | Mutable anytime |
| **Monitoring** | **Enhanced monitoring** | **Checked** \| Granularity: **`60 seconds`** | Negligible CW cost | Mutable anytime |
| **Additional config** | **Initial database name** | `voiceseek` *(CRITICAL — do not leave blank!)* | Free | Only created at launch |
| **Additional config** | **Backup retention / Window** | **`14 days`** (or `7 days`) \| Backup & Encryption **Enabled** | Included up to 100% DB size | Mutable anytime |
| **Additional config** | **Encryption → KMS key** | **`voiceseek-prod-kms`** (`2c0f4c51-bd14-4da7-8aa7-e2cd8542cbb9`) | Included | **Immutable** after creation! |
| **Additional config** | **Log exports** | Check **`PostgreSQL log`** + **`Upgrade log`** | Standard CW ingestion | Mutable anytime |
| **Additional config** | **Deletion protection** | Check **`Enable deletion protection`** *(uncheck during teardown!)* | Free | Mutable anytime |

> [!IMPORTANT]
> **Three Critical Production Settings That Are Easy to Miss:**
> 1. **Initial database name (`voiceseek`)** inside **`Additional configuration`** (collapsed by default!) — if you leave it blank, RDS creates *no* `voiceseek` database!
> 2. **Encryption (`voiceseek-prod-kms`)** — **IMMUTABLE** once created! If you leave `aws/rds` by mistake, you can only fix it via snapshot copy & re-create.
> 3. **Select `db.t4g.small` (NOT `db.m6g.large`) and `20 GiB` (NOT `100 GiB`)** after clicking the `Production` template — `Production` template defaults to large expensive hardware (`$218+/mo`), whereas `db.t4g.small` Multi-AZ + `20 GiB gp3` unlocks every single production feature (Multi-AZ failover, RDS Proxy, KMS, Performance Insights) for **`~$0.064/hr` (`~$1.54/day`)** against your credits!

---

## Field-by-Field Deep Dive

### 1. `Multi-AZ DB instance` vs. `Single-AZ` vs. `Multi-AZ DB cluster`
* **`Multi-AZ DB instance` (Chosen):** AWS provisions 1 Primary (`us-east-2a`) + 1 Synchronous Standby (`us-east-2b`) with automatic DNS failover in ~60s (cut to **~5–15s** when paired with **RDS Proxy** in Step `4.5`).
* **`Multi-AZ DB cluster`:** Provisions 1 Writer + **2** Readers across 3 AZs (`3×` cost — overkill unless read-heavy horizontal scaling is needed).

### 2. Why `Self managed` Credentials Now → Then `voiceseek/prod/db` in Secrets Manager (`4.4`)?
* When RDS uses **`Managed in AWS Secrets Manager`**, AWS forces an auto-generated secret name (`rds!db-<uuid>`), which doesn't match the `secret:voiceseek/prod/db*` IAM policy we scoped on `voiceseek-backend-ec2-role` and `voiceseek-dialer-ec2-role`.
* Choosing **`Self managed`** at launch and then immediately storing the credentials in **`voiceseek/prod/db`** (`Credentials for Amazon RDS database`) with **`voiceseek-prod-kms`** gives us **both** exact IAM ARN matching AND native automatic Secrets Manager password rotation!

### 3. Why `db.t4g.small` (`2 GiB` RAM) Instead of `db.t4g.micro` (`1 GiB` RAM)?
* `db.t4g.micro` saves ~$0.03/hr, **but AWS blocks Performance Insights on `.micro` instances**. Using `db.t4g.small` lets you inspect real SQL wait events and top queries in Performance Insights (`7 days FREE`) during Step 9! *(And when finished for the day, you can **Stop** RDS in the console for up to 7 days at a time to pause compute charges!)*

---

## Verification & Immediate Next Step

1. Walk carefully through every section (don't forget to expand **`Additional configuration`** at the bottom to set `Initial database name = voiceseek`, **`AWS KMS key = voiceseek-prod-kms`**, `Log exports`, and `Enable deletion protection`!).
2. **AWS Free Plan Backup Quirk Note:** Free Plan accounts enforce `Backup retention period = 0` (`Enable automated backup` unchecked/greyed out). If the Console UI still throws `"The specified backup retention period exceeds the maximum available to free tier customers"`, uncheck **`Copy tags to automated backup`** (which can cause the UI to send a cached `7` days), or use `aws rds create-db-instance ... --backup-retention-period 0` in AWS CloudShell.
3. **Verified Live Deployment (`voiceseek-prod-db`):** `db.t4g.micro`, Single-AZ (`us-east-2a`), `PostgreSQL 16`, `20 GiB gp3` (autoscaling `1000 GiB`), `Public access: Disabled`, `IAM Authentication: Enabled`, `voiceseek-db-sg`, `voiceseek-prod-kms`, `Deletion protection: Enabled`.
4. Next (**Mini-Step `4.4`**): Store **`voiceseek/prod/db`** in Secrets Manager while RDS finishes provisioning!

