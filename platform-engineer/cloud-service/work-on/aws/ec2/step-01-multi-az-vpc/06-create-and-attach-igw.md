# Step 1 — Mini-Step 1.2a: Create & Attach Internet Gateway (`Create internet gateway` Screen Deep Dive)

**AWS Console Path:** `VPC → Virtual private cloud → Internet gateways → Create internet gateway` (`us-east-2` / Ohio)  
**Parent Runbook:** [voiceseek-ec2-complete-runbook.md](../voiceseek-ec2-complete-runbook.md) (`Step 1 — Sub-part 1.2`)  
**Purpose:** Create a horizontally scaled, redundant **Internet Gateway (IGW)** and attach it to `voiceseek-prod-vpc` (`vpc-0fcfda76ad0940eec`) so our **Public Subnets** (where ALBs and NAT Gateways live) can communicate with the public internet.

---

## Where to Go in the AWS Console

You have two quick ways to get there from your current **Subnets** screen:
1. **Left Sidebar (Fastest from your current screen):** Look at the **VPC left navigation menu** under **`Virtual private cloud`** (right below `Your VPCs`, `Subnets`, `Route tables`) → click **`Internet gateways`** → click the black **`Create internet gateway`** button on the top right.
2. **Top AWS Search Bar (`Alt+S`):** Type **`Internet gateways`** → click **Internet gateways** *(VPC feature)* → click **`Create internet gateway`**.

---

## Quick Reference Table (`Create internet gateway` & `Attach to VPC` Fields)

### Part A — `Create internet gateway` Screen
| # | Exact AWS Console Field Name | Value to Enter | Cost Impact | Can Be Changed Later? |
| :--- | :--- | :--- | :--- | :--- |
| **1** | `Name tag` | `voiceseek-prod-igw` | `$0.00/hr` | Yes (anytime) |
| **2** | `Tags` *(optional extra)* | `Name` (auto) + `Environment = prod` | `$0` | Yes (anytime) |

### Part B — `Attach to VPC` Screen (Immediately After Creation)
| # | Exact AWS Console Field Name | Value to Select | Cost Impact | Can Be Changed Later? |
| :--- | :--- | :--- | :--- | :--- |
| **3** | `Available VPCs` | `vpc-0fcfda76ad0940eec (voiceseek-prod-vpc)` | `$0` | Yes (detachable if unused) |

---

## Field-by-Field Deep Dive (With Production & Interview Details)

### Field 1: `Name tag`
* **Exact Field Name:** `Name tag`
* **Exact Value to Put:**
  ```text
  voiceseek-prod-igw
  ```
* **Why We Put This Value:**
  * Follows `<project>-<env>-igw` naming (`voiceseek-prod-igw`) so it is immediately recognizable when editing Route Tables (`0.0.0.0/0 → igw-xxx`) or auditing VPCs.
* **Everything You Need to Know About an Internet Gateway (IGW):**
  * **Cost (`$0.00/hr`):** Creating and attaching an IGW is **completely free** (AWS only charges standard outbound **data transfer out** to the internet at ~$0.09/GB after the free tier, never an hourly fee for the IGW itself).
  * **Built-in High Availability:** Unlike a NAT Gateway (which is zonal), an **IGW is regional, horizontally scaled, redundant, and highly available by default**. There is zero bandwidth bottleneck or single-AZ failure point on an IGW!
  * **How IGW Works Under the Hood (Interview Favorite):**
    1. Acts as a VPC edge router for IPv4 & IPv6 internet traffic.
    2. Performs **1:1 Network Address Translation (NAT)** between a resource's private VPC IP (`10.0.x.x`) and its public IPv4 / Elastic IP (for ALBs, NAT Gateways, or public EC2s).
    3. **Only works for IPv4 resources that actually HAVE a public IPv4 / Elastic IP** (private EC2 instances without a public IP cannot use an IGW directly—they must go through a **NAT Gateway**!).

---

### Field 2: `Tags` *(Optional — Best Practice)*
* **Exact Field Name:** `Tags`
* **Exact Value to Put:** Keep auto-generated `Name = voiceseek-prod-igw`, and optionally add `Environment` = `prod` / `ManagedBy` = `manual` (or `terraform`).
* **Why We Put This Value:** Keeps resource ownership and environment boundaries clear for auditing and FinOps scripts.

---

### Field 3: `Available VPCs` (on the `Attach to VPC` Screen)
* **Exact Field Name:** `Available VPCs`
* **Exact Value to Put:** `vpc-0fcfda76ad0940eec (voiceseek-prod-vpc)`
* **Why We Put This Value:**
  * A newly created IGW starts in the **`Detached`** state—it does nothing until you attach it to a VPC.
  * Attaching it connects `voiceseek-prod-igw` to the edge of `voiceseek-prod-vpc`.
* **Everything You Need to Know About This Field:**
  * **Strict 1-to-1 Rule:** **1 VPC can only have 1 Internet Gateway attached at a time**, and **1 IGW can only attach to 1 VPC**. (The dropdown only shows VPCs that do not already have an IGW—so the Default VPC won't even appear!)
  * **CRITICAL GOTCHA — Attaching an IGW Does NOT Give Internet Access By Itself!**
    * After attaching `voiceseek-prod-igw`, **all 9 subnets are STILL completely offline** until we create a **Public Route Table** with `0.0.0.0/0 → voiceseek-prod-igw` and associate it with our 3 Public Subnets!
  * **Teardown Gotcha:** You cannot detach/delete an IGW while any Elastic IP, NAT Gateway, ALB, or public EC2 instance inside that VPC is still mapped to it (`has some mapped public address(es)` error).

---

## Verification & Immediate Next Step

1. In the left sidebar, click **Internet gateways** → **Create internet gateway**.
2. Enter **Name tag:** `voiceseek-prod-igw` → click **Create internet gateway**.
3. On the green success banner at the top, click **Attach to a VPC** (or **Actions → Attach to VPC**).
4. Select **`vpc-0fcfda76ad0940eec (voiceseek-prod-vpc)`** → click **Attach internet gateway**.
5. Verify State shows **`Attached`** to `vpc-0fcfda76ad0940eec (voiceseek-prod-vpc)`.
6. **Next Mini-Step (1.2b):** We will configure **NAT Gateways** (explaining both full Multi-AZ production `3 NAT GWs` vs. lab cost-control `1 NAT GW` or `skip for now`).
