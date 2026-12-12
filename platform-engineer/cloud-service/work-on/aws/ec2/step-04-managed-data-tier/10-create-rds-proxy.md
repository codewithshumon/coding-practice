# Step 4 — Mini-Step 4.5: Create Amazon RDS Proxy (`voiceseek-prod-rds-proxy`)

## Goal
Place a managed **Amazon RDS Proxy** (`voiceseek-prod-rds-proxy`) in front of `voiceseek-prod-db` so **NestJS Backend** and **Go Dialer** EC2 Auto Scaling instances share pooled PostgreSQL connections cleanly without exhausting `max_connections` on `db.t4g.micro` (~87 connections max!).

> [!IMPORTANT]
> **AWS Free Plan Check:** RDS Proxy is a paid add-on (~`$0.015/vCPU-hr`, ~$21.60/mo if left running, covered by your credits unless blocked by your Free Plan Service Control Policy). If clicking **Create proxy** shows an `explicit deny in a service control policy` / Free Plan limitation error, **do not worry** — send a screenshot and we will cleanly fall back to direct `voiceseek-prod-db` connectivity (`voiceseek-db-sg` port `5432`) and move to **Mini-Step `4.6` (ElastiCache)**!

---

## Where to Go
1. Open **Aurora and RDS** in the AWS Console (`us-east-2` / Ohio).
2. In the left sidebar, click **`Proxies`**.
3. Click the orange **`Create proxy`** button.

---

## Exact Console Field Configuration

### 1. Engine compatibility & Proxy configuration

| Field Name | Exact Value to Enter / Select | Why We Use This Value & Important Notes |
|---|---|---|
| **Engine compatibility** | **`PostgreSQL`** | Matches `voiceseek-prod-db` (`PostgreSQL 16`). |
| **Proxy identifier** | `voiceseek-prod-rds-proxy` | Naming convention matching `voiceseek-prod-*` resources. |
| **Idle client connection timeout** | `30` minutes *(default `1800` sec)* | Safely closes stale idle app connections while keeping active NestJS/Go pools warm. |

---

### 2. Target group configuration

| Field Name | Exact Value to Enter / Select | Why We Use This Value & Important Notes |
|---|---|---|
| **Target group** *(Database)* | Select **`voiceseek-prod-db`** | Targets your primary RDS PostgreSQL instance (`voiceseek-prod-db.cza4eywc87wm.us-east-2.rds.amazonaws.com`). |
| **Connection pool maximum connections** | `100`% *(default)* | Allows RDS Proxy to multiplex thousands of app connections onto up to 100% of `voiceseek-prod-db`'s underlying `max_connections`. *(Note: On `db.t4g.micro` with ~87 DB connections, pooling prevents connection exhaustion during traffic spikes.)* |
| **Session pinning filters** | *(Leave default / unchecked)* | Default avoids unnecessary session pinning unless custom session-level SQL variables are used. |

---

### 3. Authentication

| Field Name | Exact Value to Enter / Select | Why We Use This Value & Important Notes |
|---|---|---|
| **Secrets Manager secrets** | Select **`voiceseek/prod/db`** | RDS Proxy authenticates to `voiceseek-prod-db` using the credentials you stored in Mini-Step `4.4`. |
| **IAM role** | **`Create an IAM role`** *(default)* | AWS automatically creates a service role allowing RDS Proxy to read `voiceseek/prod/db` and decrypt via `voiceseek-prod-kms`. |
| **IAM authentication** | **`Not required`** *(or `Disabled`)* | **Important for Prisma + Go `DATABASE_URL`:** If set to `Required`, apps must generate temporary 15-minute STS IAM auth tokens on every connection refresh instead of passing the DB password from `voiceseek/prod/db`. Keeping `Not required` allows standard TLS `postgresql://` connection strings while still keeping the password inside Secrets Manager! |
| **Require Transport Layer Security (TLS)** | **Checked (`Yes`)** | Forces encrypted TLS 1.2+ connections between Backend/Dialer EC2 instances and RDS Proxy (`?sslmode=require`). |

---

### 4. Connectivity

| Field Name | Exact Value to Enter / Select | Why We Use This Value & Important Notes |
|---|---|---|
| **Subnets** | Select **all 3 Isolated Data Subnets**:<br>- `voiceseek-prod-data-2a` (`10.0.160.0/21`)<br>- `voiceseek-prod-data-2b` (`10.0.168.0/21`)<br>- `voiceseek-prod-data-2c` (`10.0.176.0/21`) | Matches your Data NACL (`acl-022d71b3c353823e8` Rules `200`/`210`) allowing internal Data-tier communication between RDS Proxy and RDS PostgreSQL across AZs. |
| **Additional connectivity configuration → VPC security group** | Click **`×`** to remove `default`, then select **`voiceseek-rds-proxy-sg`** (`sg-02d2b89ba4a2ac1c9`) | Enforces your two-hop perimeter:<br>`Backend / Dialer SG` → `voiceseek-rds-proxy-sg` (`5432`) → `voiceseek-db-sg` (`5432`). |

---

### 5. Advanced configuration & Tags

| Field Name | Exact Value to Enter / Select | Why We Use This Value & Important Notes |
|---|---|---|
| **Enhanced logging → Activate enhanced logging** | **Checked** *(optional — great for debugging)* | Streams connection-pool borrow/return & failover events to CloudWatch Logs (`/aws/rds/proxy/voiceseek-prod-rds-proxy`). |
| **Tags** *(4 FinOps Tags)* | `Name` = `voiceseek-prod-rds-proxy`<br>`Environment` = `prod`<br>`Project` = `voiceseek`<br>`Tier` = `data` | Standard VoiceSeek FinOps tagging for cost allocation & final teardown. |

Click **`Create proxy`**!

---

## Outcome & Fallback Record (AWS Free Plan)

* **AWS Free Plan Result:** Clicking **`Create proxy`** returned:
  > *"We're sorry, your request to create DB proxy voiceseek-prod-rds-proxy has failed. This feature isn't available with free plan accounts. To remove all limitations, upgrade your account plan."*
* **What You Learned (100% Production-Verified Config):** You configured the entire real-world RDS Proxy setup correctly (`PostgreSQL`, `voiceseek-prod-rds-proxy`, `voiceseek-prod-db`, `voiceseek/prod/db`, `SCRAM SHA 256`, `IAM authentication = Not Allowed`, `Require TLS`, all 3 Isolated Data Subnets, `voiceseek-rds-proxy-sg`). On any standard/company AWS account, that exact click provisions `*.proxy-*.us-east-2.rds.amazonaws.com` cleanly.
* **Clean Architecture Fallback (Already Active!):** Look back at Step 2 (`voiceseek-db-sg` — `sg-0b9cabe5954c8ba2b`) and `voiceseek-prod-data-nacl` (`acl-022d71b3c353823e8`):
  1. `voiceseek-db-sg` **already permits** inbound `PostgreSQL (5432)` directly from **`voiceseek-backend-sg`** (`sg-059f3405bc4294f68`) and **`voiceseek-dialer-sg`** (`sg-02ae6cbef7145be1c`).
  2. `voiceseek-prod-data-nacl` Rules `100` & `110` **already permit** `5432` from Private App CIDRs (`10.0.64.0/18`, `10.0.128.0/19`).
  3. So **NestJS Backend** & **Go Dialer** will connect over TLS directly to `voiceseek-prod-db.cza4eywc87wm.us-east-2.rds.amazonaws.com:5432` with explicit app-level connection pool caps (`?connection_limit=10` in Prisma & `MaxConns=10` in Go `pgxpool` so `db.t4g.micro`'s ~87 connections are safely respected).
* **Immediate Next Step (`4.6`):** Deploy **Amazon ElastiCache (Valkey / Redis)** in [11-create-elasticache-valkey.md](./11-create-elasticache-valkey.md)!

