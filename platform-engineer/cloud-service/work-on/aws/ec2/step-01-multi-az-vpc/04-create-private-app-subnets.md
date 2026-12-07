# Step 1 — Mini-Step 1.1d: Create Private App Subnets Across 3 AZs (`Create subnet` Screen Deep Dive)

**AWS Console Path:** `VPC → Subnets → Create subnet` (`us-east-2` / Ohio)  
**Parent Runbook:** [voiceseek-ec2-complete-runbook.md](../voiceseek-ec2-complete-runbook.md) (`Step 1 — Sub-part 1.1`)  
**Purpose:** Create the 3 **Private App Subnets** (`us-east-2a`, `us-east-2b`, `us-east-2c`) where all EC2 Auto Scaling Groups (Next.js, NestJS, Go Dialer), Internal ALBs, and PrivateLink Interface Endpoints will run—completely hidden from inbound public internet traffic.

---

## Quick Reference Table (`Create subnet` Fields)

| # | Exact AWS Console Field Name | Subnet 1 (`2a`) | Subnet 2 (`2b`) | Subnet 3 (`2c`) | Mutability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **1** | `VPC ID` | `vpc-0fcfda76ad0940eec (voiceseek-prod-vpc)` | *(shared top setting)* | *(shared top setting)* | **No** |
| **2** | `Subnet name` | `voiceseek-prod-private-app-2a` | `voiceseek-prod-private-app-2b` | `voiceseek-prod-private-app-2c` | Yes |
| **3** | `Availability Zone` | `us-east-2a` (`use2-az1`) | `us-east-2b` (`use2-az2`) | `us-east-2c` (`use2-az3`) | **No** |
| **4** | `IPv4 VPC CIDR block` | `10.0.0.0/16` *(auto-selected)* | `10.0.0.0/16` | `10.0.0.0/16` | **No** |
| **5** | `IPv4 subnet CIDR block` | `10.0.64.0/19` | `10.0.96.0/19` | `10.0.128.0/19` | **No** |
| **6** | `Tags` *(optional extra)* | `Name` (auto) + `Tier = private-app` | `Name` (auto) + `Tier = private-app` | `Name` (auto) + `Tier = private-app` | Yes |

*(Click **Add new subnet** after Subnet 1 and Subnet 2 so all 3 Private App Subnets are created together!)*

---

## Field-by-Field Deep Dive (With Production & Interview Details)

### Field 1: `VPC ID`
* **Exact Field Name:** `VPC ID`
* **Exact Value to Put:** `vpc-0fcfda76ad0940eec` (`voiceseek-prod-vpc`)
* **Why We Put This Value:** Places the Private App tier inside the exact same production VPC (`10.0.0.0/16`) as our Public Subnets so local VPC routing (`10.0.0.0/16 → local`) lets the Public ALB forward traffic to private EC2 targets over the AWS backbone at `$0` data transfer within the same AZ.
* **Everything You Need to Know About This Field:**
  * **Cross-AZ Traffic Cost Note (Interview Gold):** Traffic between Public ALB (`2a`) → Private EC2 (`2a`) costs **`$0.00/GB`**. Traffic crossing AZs (e.g., ALB node in `2a` → EC2 in `2b`) costs **`$0.01/GB` each way** (`$0.02/GB` round-trip). Enabling **Cross-Zone Load Balancing** evenly distributes traffic across AZs, while keeping equal EC2 counts per AZ minimizes cross-AZ charges.

---

### Field 2: `Subnet name`
* **Exact Field Name:** `Subnet name`
* **Exact Values to Put:**
  * Subnet 1: `voiceseek-prod-private-app-2a`
  * Subnet 2: `voiceseek-prod-private-app-2b`
  * Subnet 3: `voiceseek-prod-private-app-2c`
* **Why We Put These Values:**
  * Clearly distinguishes the **Private App** tier (EC2 compute with outbound NAT access) from the **Isolated Data** tier (`voiceseek-prod-data-*`, which has zero internet route at all!).
* **Everything You Need to Know About This Field:**
  * Just like Public Subnets, naming a subnet `private-app` does not make it private on its own—its **Route Table** (pointing `0.0.0.0/0` to a **NAT Gateway**, never an Internet Gateway) and **`Auto-assign public IPv4 = Off`** are what enforce privacy!

---

### Field 3: `Availability Zone`
* **Exact Field Name:** `Availability Zone`
* **Exact Values to Put:**
  * Subnet 1: `United States (Ohio) / use2-az1 (us-east-2a)`
  * Subnet 2: `United States (Ohio) / use2-az2 (us-east-2b)`
  * Subnet 3: `United States (Ohio) / use2-az3 (us-east-2c)`
* **Why We Put These Values:**
  * Aligns 1:1 with the 3 Public Subnets so every AZ (`2a`, `2b`, `2c`) has both a Public ALB/NAT subnet and a Private App EC2 subnet.
  * Lets our Auto Scaling Groups (`frontend-asg`, `backend-asg`, `dialer-asg`) spread instances evenly across all 3 AZs and survive a full AZ failure.

---

### Field 4: `IPv4 VPC CIDR block`
* **Exact Field Name:** `IPv4 VPC CIDR block`
* **Exact Value to Put:** `10.0.0.0/16` *(auto-populated)*
* **Why This Field Appears:** Confirms the Private App Subnets are carved from our `10.0.0.0/16` primary VPC block.

---

### Field 5: `IPv4 subnet CIDR block`
* **Exact Field Name:** `IPv4 subnet CIDR block`
* **Exact Values to Put:**
  * Subnet 1 (`2a`): `10.0.64.0/19`
  * Subnet 2 (`2b`): `10.0.96.0/19`
  * Subnet 3 (`2c`): `10.0.128.0/19`
* **Why We Put These Values:**
  * Why jump to **`/19`** (`8,192` IPs each, `8,187` usable) instead of `/20` or `/24`?
    1. **High-Scale Capacity & Deployments:** During **Blue/Green CodeDeploy** or **ASG Instance Refresh** (`MaxHealthyPercentage = 125–200%`), AWS temporarily runs *both* old and new EC2 fleets at the same time.
    2. **Multiple ENIs, Internal ALBs & PrivateLink Endpoints:** Internal ALBs, VPC Interface Endpoints (`ssm`, `secretsmanager`, `logs`), and multi-ENI instances all consume private IPs.
    3. **Future-Proof for EKS/Containers:** If you ever run EKS worker nodes in these same subnets (`vpc-cni`), every Pod consumes an IP from this subnet—`/19` prevents IP exhaustion!
  * **Why start at `.64` and jump by `32`?**
    * Public Subnets used `10.0.0.0/20`, `10.0.16.0/20`, `10.0.32.0/20` (`0`–`47`, with `48`–`63` kept as clean reserved buffer).
    * For a **`/19`**, `32 - 19 = 13` host bits ($2^{13} = 8,192$ IPs). The 3rd octet step size is $2^5 = \mathbf{32}$ (`0, 32, 64, 96, 128, 160...`):
      * `10.0.64.0/19` → `10.0.64.0` – `10.0.95.255`
      * `10.0.96.0/19` → `10.0.96.0` – `10.0.127.255`
      * `10.0.128.0/19` → `10.0.128.0` – `10.0.159.255`
    * Everything aligns cleanly on power-of-2 boundaries with **zero overlap**, leaving `10.0.160.0` onward free for our Isolated Data Subnets!

---

### Field 6: `Tags` *(Optional — Best Practice)*
* **Exact Field Name:** `Tags`
* **Exact Value to Put:** Keep auto-generated `Name` tag, and optionally add `Tier` = `private-app`.
* **Why We Put This Value:**
  * Allows Terraform data sources (`filter { name = "tag:Tier" values = ["private-app"] }`), Packer, and Auto Scaling Groups to dynamically select all Private App Subnets without hardcoding subnet IDs.
  * *(Preview for EKS: EKS private node subnets require `kubernetes.io/role/internal-elb = 1` and `karpenter.sh/discovery = voiceseek-prod-eks`.)*

---

## Verification & Immediate Next Step

1. Enter all 3 Private App Subnets (`voiceseek-prod-private-app-2a`, `2b`, `2c`) using **Add new subnet**.
2. Click **Create subnet** at the bottom right.
3. Verify all 3 subnets appear under **Subnets** with State = `Available` and `8187` Available IPv4 addresses each.
4. **Next Mini-Step (1.1e):** We will create the 3 **Isolated Data Subnets** (`10.0.160.0/21`, `10.0.168.0/21`, `10.0.176.0/21`) for RDS Multi-AZ, RDS Proxy, and ElastiCache.
