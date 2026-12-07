# Step 1 — Mini-Step 1.2d: Create & Wire Private App Route Table (`Route tables` Screen Deep Dive)

**AWS Console Path:** `VPC → Virtual private cloud → Route tables → Create route table` (`us-east-2` / Ohio)  
**Parent Runbook:** [voiceseek-ec2-complete-runbook.md](../voiceseek-ec2-complete-runbook.md) (`Step 1 — Sub-part 1.2`)  
**Purpose:** Create **`voiceseek-prod-private-app-rt`**, route outbound internet traffic (`0.0.0.0/0`) through **`voiceseek-prod-nat-2a` (`nat-0e79c3e623fe6e538`)**, and explicitly associate our **3 Private App Subnets** (`2a`, `2b`, `2c`). This gives EC2 instances outbound internet access (Twilio, Telnyx, OpenAI, OS updates) while staying completely unreachable from the public internet.

---

## Where to Go in the AWS Console

1. **Left Sidebar (Fastest from your current screen):** Click **`Route tables`** under **`Virtual private cloud`** → click **`Create route table`** (top right).
2. **Top AWS Search Bar (`Alt+S`):** Type **`Route tables`** → click **Route tables** *(VPC feature)* → click **`Create route table`**.

---

## Quick Reference Table (All 3 Parts of Private App Route Table Setup)

> **1-Route-Table (Lab / 1 NAT) vs. 3-Route-Tables (Full 3-AZ Production):**
> * **Today (1 NAT GW in `2a`):** All 3 Private App Subnets share one Route Table (`voiceseek-prod-private-app-rt`) pointing `0.0.0.0/0 → voiceseek-prod-nat-2a`.
> * **Full 3-AZ Production (3 NAT GWs):** You create **3 separate Private Route Tables** (`...-rt-2a → nat-2a`, `...-rt-2b → nat-2b`, `...-rt-2c → nat-2c`) so every AZ uses its own local NAT Gateway (zero cross-AZ `$0.01/GB` fees and zero single-AZ failure domain!).

### Part A — `Create route table` Screen
| # | Exact AWS Console Field Name | Value to Put | Cost Impact | Mutability |
| :--- | :--- | :--- | :--- | :--- |
| **1** | `Name - optional` | `voiceseek-prod-private-app-rt` | `$0` | Yes |
| **2** | `VPC` | `vpc-0fcfda76ad0940eec (voiceseek-prod-vpc)` | `$0` | **No** |
| **3** | `Tags` *(optional extra)* | `Name` (auto) + `Tier = private-app` | `$0` | Yes |

### Part B — `Routes → Edit routes → Add route`
| # | Exact AWS Console Field Name | Value to Put | Existing Route |
| :--- | :--- | :--- | :--- |
| **4** | `Destination` | `0.0.0.0/0` | Keep `10.0.0.0/16 → local` |
| **5** | `Target` | `NAT Gateway` → `nat-0e79c3e623fe6e538 (voiceseek-prod-nat-2a)` | — |

### Part C — `Subnet associations → Edit subnet associations`
| # | Exact AWS Console Field Name | Subnets to Check |
| :--- | :--- | :--- |
| **6** | `Available subnets` | Check **ONLY** the 3 Private App Subnets:<br>• `voiceseek-prod-private-app-2a` (`10.0.64.0/19`)<br>• `voiceseek-prod-private-app-2b` (`10.0.96.0/19`)<br>• `voiceseek-prod-private-app-2c` (`10.0.128.0/19`) |

---

## Field-by-Field Deep Dive (With Production & Interview Details)

### Field 1: `Name - optional`
* **Exact Field Name:** `Name - optional`
* **Exact Value to Put:**
  ```text
  voiceseek-prod-private-app-rt
  ```
* **Why We Put This Value:** Clearly distinguishes the **Private App** route table (`0.0.0.0/0 → NAT`) from `voiceseek-prod-public-rt` (`→ IGW`) and `voiceseek-prod-data-rt` (`local` only).

---

### Field 2: `VPC`
* **Exact Field Name:** `VPC`
* **Exact Value to Put:** `vpc-0fcfda76ad0940eec (voiceseek-prod-vpc)`
* **Why We Put This Value:** Attaches this route table to our production VPC and initializes `10.0.0.0/16 → local` so Private App EC2 instances can reach Public ALBs and Isolated Data RDS/ElastiCache internally.

---

### Field 3: `Tags` *(Optional — Best Practice)*
* **Exact Field Name:** `Tags`
* **Exact Value to Put:** Keep auto-generated `Name = voiceseek-prod-private-app-rt`, optionally add `Tier = private-app`.

---

### Field 4 & 5: `Destination` & `Target` (Inside `Routes → Edit routes → Add route`)
* **Exact Field Names:** `Destination` and `Target`
* **Exact Values to Put:**
  * `Destination`: `0.0.0.0/0`
  * `Target`: Choose **`NAT Gateway`** from the dropdown → select **`nat-0e79c3e623fe6e538 (voiceseek-prod-nat-2a)`**
* **Why We Put These Values:**
  * Every outbound request from your EC2 instances (`Twilio`, `Telnyx`, `OpenAI`, `apt update`, `CloudWatch`) does not match `10.0.0.0/16`, so it hits `0.0.0.0/0` and routes to `voiceseek-prod-nat-2a`.
  * Later, in Sub-part `1.3`, we will also add the **S3 Gateway Endpoint (`pl-xxx → vpce-xxx`)** to this exact Route Table! Because S3's prefix list is *more specific* than `0.0.0.0/0`, S3 traffic will bypass the NAT Gateway automatically (`$0.00` data processing fee!).
* **Everything You Need to Know About NAT Routes (CRITICAL GOTCHAS):**
  * **Why Public & Private Subnets Must NEVER Share a Route Table:**
    * If a Private App Subnet accidentally used `public-rt` (`0.0.0.0/0 → igw`), its EC2s still wouldn't have public IPs, so outbound internet would break AND it violates tier isolation!
  * **`Blackhole` Route Status (Top Production Incident Cause!):**
    * If you delete `voiceseek-prod-nat-2a` later (e.g., to save `$33/mo` while pausing the lab), this Route Table's `0.0.0.0/0` route changes from **`Active`** to **`Blackhole`**!
    * Any private EC2 instance trying to reach the internet while a route is `Blackhole` will silently time out until you remove the `Blackhole` route or point it to a new NAT Gateway.

---

### Field 6: `Explicit Subnet Associations` (Inside `Subnet associations → Edit subnet associations`)
* **Exact Field Name:** `Subnets` (checkbox list)
* **Exact Values to Check:**
  * `voiceseek-prod-private-app-2a` (`subnet-01c81ad9f5f5ce5e1`)
  * `voiceseek-prod-private-app-2b` (`subnet-0ee67bec3187b3304`)
  * `voiceseek-prod-private-app-2c` (`subnet-0e410e4e75c97b88c`)
* **CRITICAL RULE:** Do **NOT** check the 3 Public Subnets (they already belong to `public-rt`) and do **NOT** check the 3 Isolated Data Subnets (`data-2a/2b/2c` must NEVER have a `0.0.0.0/0` route to NAT!).

---

## Verification & Immediate Next Step

1. Create **`voiceseek-prod-private-app-rt`** inside `vpc-0fcfda76ad0940eec (voiceseek-prod-vpc)`.
2. Under **Routes → Edit routes → Add route**: add `0.0.0.0/0 → NAT Gateway (nat-0e79c3e623fe6e538)` → **Save changes** (verify Status = **`Active`**).
3. Under **Subnet associations → Edit subnet associations**: check **ONLY** `voiceseek-prod-private-app-2a`, `2b`, `2c` → **Save associations**.
4. **Next Mini-Step (1.2e):** We will create the explicit **Isolated Data Route Table (`voiceseek-prod-data-rt`)** (`10.0.0.0/16 → local` ONLY) for the 3 Data Subnets so zero subnets remain unassociated on the VPC Main Route Table!
