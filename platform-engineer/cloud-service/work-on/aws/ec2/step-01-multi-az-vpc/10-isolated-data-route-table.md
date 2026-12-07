# Step 1 — Mini-Step 1.2e: Create & Wire Isolated Data Route Table (`Route tables` Screen Deep Dive)

**AWS Console Path:** `VPC → Virtual private cloud → Route tables → Create route table` (`us-east-2` / Ohio)  
**Parent Runbook:** [voiceseek-ec2-complete-runbook.md](../voiceseek-ec2-complete-runbook.md) (`Step 1 — Sub-part 1.2`)  
**Purpose:** Create **`voiceseek-prod-data-rt`** containing **ONLY `10.0.0.0/16 → local`** (zero `0.0.0.0/0` internet route!) and explicitly associate our **3 Isolated Data Subnets** (`2a`, `2b`, `2c`) so RDS and ElastiCache are strictly locked inside the VPC with zero unassociated subnets left on the Main Route Table.

---

## Where to Go in the AWS Console

1. **Left Sidebar (Fastest from your current screen):** You are already on **`Route tables`** → click the black **`Create route table`** button (top right).
2. **Top AWS Search Bar (`Alt+S`):** Type **`Route tables`** → click **Route tables** *(VPC feature)* → click **`Create route table`**.

---

## Quick Reference Table (All 3 Parts of Isolated Data Route Table Setup)

### Part A — `Create route table` Screen
| # | Exact AWS Console Field Name | Value to Put | Cost Impact | Mutability |
| :--- | :--- | :--- | :--- | :--- |
| **1** | `Name - optional` | `voiceseek-prod-data-rt` | `$0` | Yes |
| **2** | `VPC` | `vpc-0fcfda76ad0940eec (voiceseek-prod-vpc)` | `$0` | **No** |
| **3** | `Tags` *(optional extra)* | `Name` (auto) + `Tier = data` | `$0` | Yes |

### Part B — `Routes` Tab (**Do NOT Add `0.0.0.0/0`!**)
| # | Exact Field | Value to Verify |
| :--- | :--- | :--- |
| **4** | `Routes` | Keep **ONLY** `10.0.0.0/16 → local` (`Active`). **Zero `0.0.0.0/0` route!** |

### Part C — `Subnet associations → Edit subnet associations`
| # | Exact AWS Console Field Name | Subnets to Check |
| :--- | :--- | :--- |
| **5** | `Available subnets` | Check **ONLY** the 3 Isolated Data Subnets:<br>• `voiceseek-prod-data-2a` (`10.0.160.0/21`)<br>• `voiceseek-prod-data-2b` (`10.0.168.0/21`)<br>• `voiceseek-prod-data-2c` (`10.0.176.0/21`) |

---

## Field-by-Field Deep Dive (With Production & Interview Details)

### Field 1: `Name - optional`
* **Exact Field Name:** `Name - optional`
* **Exact Value to Put:**
  ```text
  voiceseek-prod-data-rt
  ```
* **Why We Put This Value:** Clearly marks this as the **Isolated Data Tier** Route Table so no engineer ever accidentally adds an IGW or NAT route here.

---

### Field 2: `VPC`
* **Exact Field Name:** `VPC`
* **Exact Value to Put:** `vpc-0fcfda76ad0940eec (voiceseek-prod-vpc)`
* **Why We Put This Value:** Attaches the route table to `voiceseek-prod-vpc` and automatically installs `10.0.0.0/16 → local`.

---

### Field 3: `Tags` *(Optional — Best Practice)*
* **Exact Field Name:** `Tags`
* **Exact Value to Put:** Keep auto-generated `Name = voiceseek-prod-data-rt`, optionally add `Tier = data`.

---

### Field 4: `Routes` (`10.0.0.0/16 → local` ONLY)
* **Exact Value to Verify:** Only 1 route exists (`10.0.0.0/16 → local`, `Active`). **Do NOT click Add route.**
* **Why We Leave Out `0.0.0.0/0` (Production Security Reason):**
  * **Zero Internet Egress or Ingress:** RDS PostgreSQL, RDS Proxy, and ElastiCache Valkey/Redis only ever need to receive connections from your Private App EC2 instances (`10.0.64.0/19` – `10.0.159.255`) inside the VPC (`10.0.0.0/16`).
  * Without a `0.0.0.0/0` route, it is **mathematically impossible** for a packet from these subnets to leave `voiceseek-prod-vpc` to the internet—even if an attacker exploits a bug or someone misconfigures a Security Group!
  * *(Note: AWS automated backups to S3, Multi-AZ replication, and CloudWatch RDS logs travel over AWS's underlying control-plane / hypervisor network—they do NOT need a VPC `0.0.0.0/0` route!)*

---

### Field 5: `Explicit Subnet Associations` (`voiceseek-prod-data-2a`, `2b`, `2c`)
* **Exact Values to Check:**
  * `voiceseek-prod-data-2a` (`subnet-04dfe9d7b0583d601`)
  * `voiceseek-prod-data-2b` (`subnet-084636d4c442ee0a0`)
  * `voiceseek-prod-data-2c` (`subnet-0a2bd369b8b84563d`)
* **Why Explicit Association Beats Leaving Them on the VPC Main Route Table:**
  * Even though the VPC's Main Route Table (`rtb-08b01783f395c2862`) also only has `10.0.0.0/16 → local`, relying on implicit Main Route Table associations is an anti-pattern in real production:
    1. If someone later edits the Main Route Table by mistake, all unassociated subnets instantly inherit that mistake.
    2. Security audits (AWS Security Hub / AWS Config / Terraform drift checks) flag subnets without explicit route table associations.
  * Once you save these 3 associations, **`Subnets without explicit associations` drops to `0`**—all **9 subnets** are cleanly and explicitly routed (`3 Public`, `3 Private App`, `3 Isolated Data`)!

---

## Verification & Immediate Next Step

1. On **Route tables**, click **`Create route table`**.
2. Enter **Name:** `voiceseek-prod-data-rt`, select **VPC:** `vpc-0fcfda76ad0940eec (voiceseek-prod-vpc)` → click **`Create route table`**.
3. Verify the **`Routes`** tab has **only** `10.0.0.0/16 → local`.
4. Click the **`Subnet associations`** tab → **`Edit subnet associations`** → check **`voiceseek-prod-data-2a`**, **`2b`**, **`2c`** → click **`Save associations`**.
5. Verify **`Subnets without explicit associations (0)`** is now `0`!
6. **Next Mini-Step (1.3a):** We will create our free **S3 VPC Gateway Endpoint** so private EC2 instances can talk to S3 over AWS's internal backbone without paying NAT Gateway `$0.045/GB` data fees!
