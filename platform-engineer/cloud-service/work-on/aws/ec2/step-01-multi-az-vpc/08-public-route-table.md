# Step 1 — Mini-Step 1.2c: Create & Wire Public Route Table (`Route tables` Screen Deep Dive)

**AWS Console Path:** `VPC → Virtual private cloud → Route tables → Create route table` (`us-east-2` / Ohio)  
**Parent Runbook:** [voiceseek-ec2-complete-runbook.md](../voiceseek-ec2-complete-runbook.md) (`Step 1 — Sub-part 1.2`)  
**Purpose:** Create **`voiceseek-prod-public-rt`**, add the default internet route (`0.0.0.0/0 → voiceseek-prod-igw`), and explicitly associate our **3 Public Subnets** (`2a`, `2b`, `2c`). This is the exact step that officially makes those 3 subnets "Public" (enabling our ALB and `voiceseek-prod-nat-2a` to reach the internet).

---

## Where to Go in the AWS Console

1. **Left Sidebar (Fastest from your current screen):** Under **`Virtual private cloud`** (right below `Subnets` and above `Internet gateways`), click **`Route tables`** → click the black **`Create route table`** button (top right).
2. **Top AWS Search Bar (`Alt+S`):** Type **`Route tables`** → click **Route tables** *(VPC feature)* → click **`Create route table`**.

---

## Quick Reference Table (All 3 Parts of Public Route Table Setup)

### Part A — `Create route table` Screen
| # | Exact AWS Console Field Name | Value to Put | Cost Impact | Mutability |
| :--- | :--- | :--- | :--- | :--- |
| **1** | `Name - optional` | `voiceseek-prod-public-rt` | `$0` | Yes |
| **2** | `VPC` | `vpc-0fcfda76ad0940eec (voiceseek-prod-vpc)` | `$0` | **No** |
| **3** | `Tags` *(optional extra)* | `Name` (auto) + `Tier = public` | `$0` | Yes |

### Part B — `Routes → Edit routes → Add route`
| # | Exact AWS Console Field Name | Value to Put | Existing Route |
| :--- | :--- | :--- | :--- |
| **4** | `Destination` | `0.0.0.0/0` | Keep `10.0.0.0/16 → local` *(cannot be deleted)* |
| **5** | `Target` | `Internet Gateway` → `igw-07e6679a0e64619b9 (voiceseek-prod-igw)` | — |

### Part C — `Subnet associations → Edit subnet associations`
| # | Exact AWS Console Field Name | Subnets to Check |
| :--- | :--- | :--- |
| **6** | `Available subnets` | Check **ONLY** the 3 Public Subnets:<br>• `voiceseek-prod-public-2a` (`10.0.0.0/20`)<br>• `voiceseek-prod-public-2b` (`10.0.16.0/20`)<br>• `voiceseek-prod-public-2c` (`10.0.32.0/20`) |

---

## Field-by-Field Deep Dive (With Production & Interview Details)

### Field 1: `Name - optional`
* **Exact Field Name:** `Name - optional`
* **Exact Value to Put:**
  ```text
  voiceseek-prod-public-rt
  ```
* **Why We Put This Value:** Clearly identifies this as the Public Tier Route Table (`<project>-<env>-<tier>-rt`).
* **CRITICAL SECURITY RULE — Never Put `0.0.0.0/0 → IGW` on the Default "Main" Route Table:**
  * Every VPC starts with 1 auto-created **Main Route Table** (`Main = Yes`). Any *new* subnet you create later automatically inherits the Main Route Table if you forget to associate a custom route table!
  * In real-world production, **leave the Main Route Table isolated (`local` only)** and create **dedicated custom route tables** (`public-rt`, `private-app-rt`, `data-rt`). That way, a future subnet can never accidentally become internet-facing!

---

### Field 2: `VPC`
* **Exact Field Name:** `VPC`
* **Exact Value to Put:** `vpc-0fcfda76ad0940eec (voiceseek-prod-vpc)`
* **Why We Put This Value:** Binds this route table to our production VPC so its routes can target `igw-07e6679a0e64619b9` and associate with our 3 Public Subnets.
* **Everything You Need to Know:** A route table is permanently bound to one VPC and automatically begins with one built-in route: `10.0.0.0/16 → local` (which lets all 9 subnets talk internally across AZs).

---

### Field 3: `Tags` *(Optional — Best Practice)*
* **Exact Field Name:** `Tags`
* **Exact Value to Put:** Keep auto-generated `Name = voiceseek-prod-public-rt`, optionally add `Tier = public`.

---

### Field 4 & 5: `Destination` & `Target` (Inside `Routes → Edit routes → Add route`)
* **Exact Field Names:** `Destination` and `Target`
* **Exact Values to Put:**
  * `Destination`: `0.0.0.0/0`
  * `Target`: Choose **`Internet Gateway`** from the dropdown → select **`igw-07e6679a0e64619b9 (voiceseek-prod-igw)`**
* **Why We Put These Values:**
  * **`0.0.0.0/0`** means **"all IPv4 addresses not matched by a more specific route"** (i.e., the entire public internet).
  * **How Longest Prefix Match Works (Guaranteed Interview Question!):**
    * Your Route Table now has **two** routes:
      1. `10.0.0.0/16 → local` (prefix `/16`)
      2. `0.0.0.0/0 → igw-07e6679a0e64619b9` (prefix `/0`)
    * When an ALB in a Public Subnet sends a packet to an EC2 server at `10.0.65.10`, BOTH rules match (`10.0.65.10` is inside `10.0.0.0/16` AND `0.0.0.0/0`). AWS **always picks the most specific (longest) prefix (`/16` > `/0`)**, so internal traffic stays inside the VPC (`local`), while internet traffic (`8.8.8.8`, user IPs) matches `0.0.0.0/0` and exits via the IGW!

---

### Field 6: `Explicit Subnet Associations` (Inside `Subnet associations → Edit subnet associations`)
* **Exact Field Name:** `Subnets` (checkbox list)
* **Exact Values to Check:**
  * `voiceseek-prod-public-2a` (`subnet-0a47e53997ce3affb`)
  * `voiceseek-prod-public-2b` (`subnet-091b511eed594bce3`)
  * `voiceseek-prod-public-2c` (`subnet-02ec9397a112d427e`)
* **Why We Do Explicit Associations:**
  * **Never** check Private App (`10.0.64.0/19`+) or Isolated Data (`10.0.160.0/21`+) subnets here—checking a Private/Data subnet on `public-rt` would immediately expose it to the IGW!
  * One subnet can belong to **only 1 Route Table** at a time (1 Route Table can cover many subnets).

---

## Verification & Immediate Next Step

1. Go to **VPC → Route tables → Create route table**:
   * **Name:** `voiceseek-prod-public-rt`
   * **VPC:** `vpc-0fcfda76ad0940eec (voiceseek-prod-vpc)`
   * Click **Create route table**.
2. Open the **Routes** tab below → click **Edit routes** → **Add route**:
   * **Destination:** `0.0.0.0/0` | **Target:** `Internet Gateway` → `voiceseek-prod-igw`
   * Click **Save changes**.
3. Open the **Subnet associations** tab → under **Explicit subnet associations**, click **Edit subnet associations**:
   * Check ONLY **`voiceseek-prod-public-2a`**, **`voiceseek-prod-public-2b`**, and **`voiceseek-prod-public-2c`**.
   * Click **Save associations**.
4. **Next Mini-Step (1.2d):** We will create **`voiceseek-prod-private-app-rt`** routing `0.0.0.0/0 → voiceseek-prod-nat-2a` for your 3 Private App Subnets!
