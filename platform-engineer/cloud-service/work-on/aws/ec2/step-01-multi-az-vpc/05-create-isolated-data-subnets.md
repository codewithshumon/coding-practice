# Step 1 — Mini-Step 1.1e: Create Isolated Data Subnets Across 3 AZs (`Create subnet` Screen Deep Dive)

**AWS Console Path:** `VPC → Subnets → Create subnet` (`us-east-2` / Ohio)  
**Parent Runbook:** [voiceseek-ec2-complete-runbook.md](../voiceseek-ec2-complete-runbook.md) (`Step 1 — Sub-part 1.1`)  
**Purpose:** Create the 3 **Isolated Data Subnets** (`us-east-2a`, `us-east-2b`, `us-east-2c`) exclusively for **Amazon RDS PostgreSQL (Multi-AZ + Read Replica)**, **RDS Proxy**, and **Amazon ElastiCache (Valkey/Redis)** — with **zero internet route** (neither IGW nor NAT Gateway).

---

## Quick Reference Table (`Create subnet` Fields)

| # | Exact AWS Console Field Name | Subnet 1 (`2a`) | Subnet 2 (`2b`) | Subnet 3 (`2c`) | Mutability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **1** | `VPC ID` | `vpc-0fcfda76ad0940eec (voiceseek-prod-vpc)` | *(shared top setting)* | *(shared top setting)* | **No** |
| **2** | `Subnet name` | `voiceseek-prod-data-2a` | `voiceseek-prod-data-2b` | `voiceseek-prod-data-2c` | Yes |
| **3** | `Availability Zone` | `us-east-2a` (`use2-az1`) | `us-east-2b` (`use2-az2`) | `us-east-2c` (`use2-az3`) | **No** |
| **4** | `IPv4 VPC CIDR block` | `10.0.0.0/16` *(auto-selected)* | `10.0.0.0/16` | `10.0.0.0/16` | **No** |
| **5** | `IPv4 subnet CIDR block` | `10.0.160.0/21` | `10.0.168.0/21` | `10.0.176.0/21` | **No** |
| **6** | `Tags` *(optional extra)* | `Name` (auto) + `Tier = data` | `Name` (auto) + `Tier = data` | `Name` (auto) + `Tier = data` | Yes |

*(Click **Add new subnet** after Subnet 1 and Subnet 2 so all 3 Isolated Data Subnets are created together!)*

---

## Field-by-Field Deep Dive (With Production & Interview Details)

### Field 1: `VPC ID`
* **Exact Field Name:** `VPC ID`
* **Exact Value to Put:** `vpc-0fcfda76ad0940eec` (`voiceseek-prod-vpc`)
* **Why We Put This Value:** Places the database and cache tier inside `voiceseek-prod-vpc` so Private App EC2 instances can connect to RDS Proxy / RDS / ElastiCache over private VPC routing (`10.0.0.0/16 → local`).

---

### Field 2: `Subnet name`
* **Exact Field Name:** `Subnet name`
* **Exact Values to Put:**
  * Subnet 1: `voiceseek-prod-data-2a`
  * Subnet 2: `voiceseek-prod-data-2b`
  * Subnet 3: `voiceseek-prod-data-2c`
* **Why We Put These Values:**
  * Clearly separates the **Isolated Data** tier (`data-*`) from the **Private App** tier (`private-app-*`).
* **Everything You Need to Know About This Field (Why a Separate 3rd Tier?):**
  * **Zero-Internet Defense-in-Depth (Interview Key Point):** App EC2 instances *need* outbound internet access (via NAT Gateway) to call Twilio, Telnyx, OpenAI, and OS updates. **Databases and Redis caches NEVER need outbound internet access!**
  * By placing RDS and ElastiCache in their own subnets attached to a **Local-Only Route Table** (no IGW and no NAT Gateway) + strict **Network ACLs**, even if someone misconfigures a Security Group or sets `PubliclyAccessible = Yes` on RDS by mistake, the database **physically cannot route packets to or from the internet**.

---

### Field 3: `Availability Zone`
* **Exact Field Name:** `Availability Zone`
* **Exact Values to Put:**
  * Subnet 1: `United States (Ohio) / use2-az1 (us-east-2a)`
  * Subnet 2: `United States (Ohio) / use2-az2 (us-east-2b)`
  * Subnet 3: `United States (Ohio) / use2-az3 (us-east-2c)`
* **Why We Put These Values:**
  * **RDS Multi-AZ & ElastiCache Requirement:** Both RDS DB Subnet Groups and ElastiCache Subnet Groups require subnets across **at least 2 AZs** so AWS can place the Primary in one AZ (`2a`) and the synchronous Standby in another (`2b`)—plus a Read Replica in `2c`!
  * **RDS Proxy Requirement:** RDS Proxy also deploys ENIs across all subnets in the subnet group for Multi-AZ high availability.

---

### Field 4: `IPv4 VPC CIDR block`
* **Exact Field Name:** `IPv4 VPC CIDR block`
* **Exact Value to Put:** `10.0.0.0/16` *(auto-populated)*
* **Why This Field Appears:** Confirms the Data Subnets are carved from our `10.0.0.0/16` VPC CIDR block.

---

### Field 5: `IPv4 subnet CIDR block`
* **Exact Field Name:** `IPv4 subnet CIDR block`
* **Exact Values to Put:**
  * Subnet 1 (`2a`): `10.0.160.0/21`
  * Subnet 2 (`2b`): `10.0.168.0/21`
  * Subnet 3 (`2c`): `10.0.176.0/21`
* **Why We Put These Values:**
  * **Why `/21` (`2,048` IPs, `2,043` usable) instead of `/19`?**
    * Databases, RDS Proxy, and Redis clusters use far fewer IP addresses than auto-scaling EC2 fleets or EKS Pods, so `2,043` usable IPs per AZ is huge headroom while preserving `10.0.184.0`–`10.0.255.255` (`18,432` IPs) for future tiers (e.g., Transit Gateway, Firewall, or Bastion/VPN subnets).
  * **Why start at `.160` and jump by `8`?**
    * Private App Subnets ended at `10.0.159.255` (`10.0.128.0/19`).
    * For a **`/21`**, `32 - 21 = 11` host bits ($2^{11} = 2,048$ IPs). The 3rd octet step size is $2^3 = \mathbf{8}$:
      * `10.0.160.0/21` → `10.0.160.0` – `10.0.167.255`
      * `10.0.168.0/21` → `10.0.168.0` – `10.0.175.255`
      * `10.0.176.0/21` → `10.0.176.0` – `10.0.183.255`
  * **RDS Proxy IP Gotcha (Important):** Amazon RDS Proxy warns or fails if a subnet has fewer than ~`8`–`15` free IPs when scaling connections. With `/21` (`2,043` free IPs), you will never hit that limit.

---

### Field 6: `Tags` *(Optional — Best Practice)*
* **Exact Field Name:** `Tags`
* **Exact Value to Put:** Keep auto-generated `Name` tag, and optionally add `Tier` = `data`.
* **Why We Put This Value:** Allows Terraform/AWS Config compliance rules to verify that only databases/caches (and zero public resources) ever live in `Tier=data` subnets.

---

## Verification & Immediate Next Step

1. Enter all 3 Isolated Data Subnets (`voiceseek-prod-data-2a`, `2b`, `2c`) using **Add new subnet**.
2. Click **Create subnet** at the bottom right.
3. Verify all **9 subnets** in `voiceseek-prod-vpc` (`3 public` + `3 private-app` + `3 data`) show State = `Available` (use **Filter by VPC** on the top-left to view only `voiceseek-prod-vpc`).
4. **Next Mini-Step (1.2a):** We will create and attach the **Internet Gateway (`voiceseek-prod-igw`)** to `voiceseek-prod-vpc` so our Public Subnets can reach the internet!
