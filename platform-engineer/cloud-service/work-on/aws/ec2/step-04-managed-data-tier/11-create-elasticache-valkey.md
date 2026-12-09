# Step 4 — Mini-Step 4.6: Create Amazon ElastiCache Cache (`voiceseek-prod-redis`)

## Goal
Deploy a private, KMS- & TLS-encrypted **Amazon ElastiCache** cache (`Valkey` or `Redis OSS`) inside your **Isolated Data Subnets** (`voiceseek-prod-cache-subnet-group`), protected by **`voiceseek-db-sg`** (`TCP 6379` from Backend & Dialer EC2 only), to power **BullMQ job queues, Socket.IO Redis adapter, Go Dialer concurrency state, and API rate limiting**.

---

## Where to Go
1. Press `Alt+S` → type **`ElastiCache`** → open **ElastiCache**.
2. Verify top-right region is **Ohio (`us-east-2`)**.
3. **Quick Subnet Group Check first:** In the left sidebar click **`Subnet groups`** and confirm **`voiceseek-prod-cache-subnet-group`** is visible! *(If it's missing because that tab wasn't submitted earlier, finish [07-create-elasticache-subnet-group.md](./07-create-elasticache-subnet-group.md) first.)*
4. In the left sidebar under **Resources**, click **`Valkey caches`** *(recommended — 100% wire-compatible with `ioredis`, `BullMQ`, and `go-redis`, and ~20% cheaper than Redis OSS; or **`Redis OSS caches`** if you prefer)* → click **`Create cache`**.

---

## Exact Console Field Configuration (Stop Before Clicking Final `Create` to Check!)

### 1. Deployment option & Creation method

| Field Name | Exact Value to Enter / Select | Why We Use This Value & Important Notes |
|---|---|---|
| **Deployment option** | **`Design your own cache`** *(Node-based cluster — NOT `Serverless`)* | **CRITICAL FOR BULLMQ + VOICEKEEK:**<br>1. `Serverless` forces Redis **Cluster Mode** (`CLUSTER SLOTS`), which breaks **BullMQ** multi-key Lua scripts unless every queue uses `{hash_tag}` prefixes.<br>2. `Design your own cache` lets us choose **Cluster mode: Disabled**, uses your **`voiceseek-prod-cache-subnet-group`** & **`voiceseek-db-sg`**, and supports **Free Tier `cache.t4g.micro`**! |
| **Creation method** | **`Easy create` OFF → choose `Configure and create a new cache`** *(or `Cluster cache`)* | Gives full control over VPC subnet group, security group, KMS encryption, and TLS. |
| **Cluster mode** | **`Disabled`** | Single primary endpoint compatible 100% out-of-the-box with **NestJS BullMQ**, **Socket.IO Redis adapter**, and **Go `go-redis`**. |

---

### 2. Cluster info & Location

| Field Name | Exact Value to Enter / Select | Why We Use This Value & Important Notes |
|---|---|---|
| **Name** | `voiceseek-prod-redis` | Naming convention matching `voiceseek-prod-*` resources. |
| **Description** | `VoiceSeek Production Valkey/Redis for BullMQ, Dialer locks & Socket.IO` | Clear audit description. |
| **Location** | **`AWS Cloud`** | Standard AWS managed ElastiCache. |
| **Multi-AZ** | **Production:** `Enabled` (`1` replica)<br>**AWS Free Plan:** Likely greyed out / disabled (`0` replicas) | Same Free Plan pattern as RDS: in production, enable Multi-AZ (`1` replica across `2a`/`2b`) for automatic failover; on AWS Free Plan, `0` replicas (Single-node `cache.t4g.micro`) keeps it inside Free Plan limits. |

---

### 3. Cluster settings (Engine, Node type, Replicas)

| Field Name | Exact Value to Enter / Select | Why We Use This Value & Important Notes |
|---|---|---|
| **Engine version** | **Latest `Valkey 8.x`** *(or `Redis 7.1`)* | `Valkey` speaks the exact Redis protocol (`redis://` / `rediss://`) expected by `ioredis`, `BullMQ`, and `go-redis`. |
| **Port** | `6379` | Matches your `voiceseek-db-sg` (`sg-0b9cabe5954c8ba2b`) & `voiceseek-prod-data-nacl` Rules `120` & `130` (`TCP 6379`). |
| **Parameter group** | Default (`default.valkey8` / `default.redis7`) | Keep default unless custom eviction (`noeviction` vs `allkeys-lru`) is needed — note BullMQ works best with `noeviction` (which is AWS ElastiCache's default for Valkey/Redis!). |
| **Node type** | **`cache.t4g.micro`** (`0.5 GiB`, 2 vCPU Graviton) | Eligible for Free Tier (`750 hrs/mo` of `t4g.micro` / `t3.micro`) and plenty for VoiceSeek queues + locks! |
| **Number of replicas** | **`0`** *(Free Plan / Single node)* — or **`1`** *(if Production Multi-AZ allowed)* | If AWS Free Plan blocks `1` replica or `Multi-AZ`, set **`0`** replicas. |

---

### 4. Connectivity & Security (Click `Next` if multi-step wizard!)

| Field Name | Exact Value to Enter / Select | Why We Use This Value & Important Notes |
|---|---|---|
| **Subnet group** | Select **`Choose existing`** → **`voiceseek-prod-cache-subnet-group`** | Places cache ENIs strictly inside your **Isolated Data Subnets** (`10.0.160/168/176.0/21`, zero Internet access). |
| **Availability Zone placement** | `No preference` *(or `us-east-2a`)* | Automatic AZ placement inside your Data Subnets. |
| **Security → Encryption at rest** | **Checked (`Enabled`)** → **`Customer managed KMS key`** → **`voiceseek-prod-kms`** (`2c0f4c51-...`) | Encrypts RDB snapshots & swap/memory overflow with your own CMK. |
| **Encryption in transit (TLS)** | **Checked (`Enabled`)** *(and `Access control: No access control` / or Redis AUTH if preferred — **VPC SG + TLS without Redis AUTH** or with AUTH secret is standard)* | **Important:** Keep **`Encryption in transit`** **Checked** (so `ioredis` & `go-redis` connect over `rediss://...:6379`), and keep **Access control = `No access control`** for clean bootstrap (since ONLY `voiceseek-backend-sg` & `voiceseek-dialer-sg` can even reach port `6379` at the network layer!). |
| **Selected security groups** | Click **`×`** to remove `default`, then select **`voiceseek-db-sg`** (`sg-0b9cabe5954c8ba2b`) | Only Backend EC2 and Dialer EC2 can reach TCP `6379`. |

---

### 5. Backup, Maintenance & Tags

| Field Name | Exact Value to Enter / Select | Why We Use This Value & Important Notes |
|---|---|---|
| **Automatic backups** | Unchecked (`0` days) *(or `1` day if allowed on Free Plan)* | Cache/BullMQ queue state shouldn't incur snapshot bloat on Free Plan. |
| **Tags** *(4 FinOps Tags)* | `Name` = `voiceseek-prod-redis`<br>`Environment` = `prod`<br>`Project` = `voiceseek`<br>`Tier` = `data` | Standard VoiceSeek FinOps tagging for cost allocation & teardown. |

---

## Verification & Outcome (Step 4 Completed!)

* **Actual AWS Console Flow Used (`Valkey` Node-Based Cluster):**
  * **Engine:** `Valkey` (`9.1.0`) | **Deployment option:** `Node-based cluster` | **Creation method:** `Cluster cache` | **Cluster mode:** `Disabled`
  * **Cluster:** `voiceseek-prod-redis` | **Node type:** `cache.t4g.micro` (`0.5 GiB`) | **Port:** `6379` | **Replicas:** `0` (`Multi-AZ` disabled for Free Plan)
  * **Connectivity:** `voiceseek-prod-cache-subnet-group` (`vpc-0fcfda76ad0940eec`, Data Subnets `2a`/`2b`/`2c`) | **Monitoring:** `Standard monitoring` (`Free`)
  * **Security:** `Encryption at rest: Enabled` with Customer managed key **`voiceseek-prod-kms`** (`2c0f4c51-bd14-4da7-8aa7-e2cd8542cbb9`), `Encryption in transit: Enabled` (`Required`), `Access control: No access control`, Security Group **`sg-0b9cabe5954c8ba2b` (`voiceseek-db-sg`)**
  * **Backup & Tags:** `Automatic backups: Enabled (1 day)` | `Tags`: `Name`, `Environment`, `Project`, `Tier`
* **Status:** **`voiceseek-prod-redis`** successfully entered `Creating` → `Available`!
* **Next Step (`Step 5`):** Move to [../step-05-golden-ami-packer/01-create-packer-builder-iam-role.md](../step-05-golden-ami-packer/01-create-packer-builder-iam-role.md) to build your immutable **Golden AMI** with HashiCorp Packer!

