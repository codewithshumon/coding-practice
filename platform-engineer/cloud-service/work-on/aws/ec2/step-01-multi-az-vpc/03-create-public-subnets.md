# Step 1 — Mini-Step 1.1c: Create Public Subnets Across 3 AZs (`Create subnet` Screen Deep Dive)

**AWS Console Path:** `VPC → Subnets → Create subnet` (`us-east-2` / Ohio)  
**Parent Runbook:** [voiceseek-ec2-complete-runbook.md](../voiceseek-ec2-complete-runbook.md) (`Step 1 — Sub-part 1.1`)  
**Purpose:** Create the 3 **Public Subnets** (one in each Availability Zone: `us-east-2a`, `us-east-2b`, `us-east-2c`). In production, **only** internet-facing **Application Load Balancers (ALBs)** and **NAT Gateways** live in Public Subnets — **never** application EC2 servers or databases.

---

## Quick Reference Table (`Create subnet` Fields)

| # | Exact AWS Console Field Name | Subnet 1 (`2a`) | Subnet 2 (`2b`) | Subnet 3 (`2c`) | Mutability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **1** | `VPC ID` | `vpc-0fcfda76ad0940eec (voiceseek-prod-vpc)` | *(shared top setting)* | *(shared top setting)* | **No** |
| **2** | `Subnet name` | `voiceseek-prod-public-2a` | `voiceseek-prod-public-2b` | `voiceseek-prod-public-2c` | Yes |
| **3** | `Availability Zone` | `us-east-2a` | `us-east-2b` | `us-east-2c` | **No** |
| **4** | `IPv4 VPC CIDR block` | `10.0.0.0/16` *(auto-selected)* | `10.0.0.0/16` | `10.0.0.0/16` | **No** |
| **5** | `IPv4 subnet CIDR block` | `10.0.0.0/20` | `10.0.16.0/20` | `10.0.32.0/20` | **No** |
| **6** | `Tags` *(optional extra)* | `Name` (auto) + `Tier = public` | `Name` (auto) + `Tier = public` | `Name` (auto) + `Tier = public` | Yes |

*(Click **Add new subnet** at the bottom after Subnet 1 and Subnet 2 so all 3 Public Subnets are created together!)*

---

## Field-by-Field Deep Dive (With Production & Interview Details)

### Field 1: `VPC ID`
* **Exact Field Name:** `VPC ID`
* **Exact Value to Put:** `vpc-0fcfda76ad0940eec` (`voiceseek-prod-vpc`)
* **Why We Put This Value:**
  * Binds these subnets inside our newly created production VPC (`10.0.0.0/16`) rather than the AWS Default VPC (`vpc-0c080b001109cbbe6`).
* **Everything You Need to Know About This Field:**
  * **Immutable:** A subnet belongs permanently to one VPC and cannot be moved to another VPC after creation.

---

### Field 2: `Subnet name`
* **Exact Field Name:** `Subnet name`
* **Exact Values to Put:**
  * Subnet 1: `voiceseek-prod-public-2a`
  * Subnet 2: `voiceseek-prod-public-2b`
  * Subnet 3: `voiceseek-prod-public-2c`
* **Why We Put These Values:**
  * Standard enterprise naming pattern `<project>-<env>-<tier>-<az-short>`. Looking at a subnet name immediately tells any engineer (or on-call responder) the project, environment, network tier, and physical Availability Zone.
* **Everything You Need to Know About This Field:**
  * Under the hood, this sets the `Name` tag on the subnet.
  * **Important Concept:** Naming a subnet `public` does **NOT** actually make it public! In AWS, a subnet is only "public" when its **Route Table** has a default route `0.0.0.0/0 → Internet Gateway (igw-xxx)` (which we will wire in Sub-part 1.2).

---

### Field 3: `Availability Zone`
* **Exact Field Name:** `Availability Zone`
* **Exact Values to Put:**
  * Subnet 1: `US East (Ohio) / us-east-2a`
  * Subnet 2: `US East (Ohio) / us-east-2b`
  * Subnet 3: `US East (Ohio) / us-east-2c`
* **Why We Put These Values:**
  * **An AWS Subnet is strictly bound to ONE Availability Zone** (it cannot span multiple AZs, unlike a VPC which spans all AZs in a region).
  * Placing one Public Subnet in each of the 3 AZs lets the **Application Load Balancer (ALB)** deploy nodes across all 3 data centers (`2a`, `2b`, `2c`), surviving an entire data-center power/fiber outage.
* **Everything You Need to Know About This Field:**
  * **ALB Requirement:** AWS **requires at least 2 subnets in 2 different Availability Zones** just to create an Application Load Balancer!
  * **AZ Name Mapping Gotcha (Interview Favorite):** `us-east-2a` in your AWS account is mapped randomly to a physical AZ ID (e.g., `use2-az1`), which may differ from `us-east-2a` in another AWS account (`use2-az2`). When sharing subnets across accounts via AWS RAM, always check the **AZ ID** (`use2-az1`), not just the AZ name.
  * **Immutable:** You cannot change a subnet's AZ after creation.

---

### Field 4: `IPv4 VPC CIDR block`
* **Exact Field Name:** `IPv4 VPC CIDR block`
* **Exact Value to Put:** `10.0.0.0/16` *(automatically populated after selecting `voiceseek-prod-vpc`)*
* **Why This Field Appears:**
  * If a VPC has multiple CIDR blocks (a primary CIDR plus secondary CIDRs like `100.64.0.0/16` for EKS Pods), you pick which parent CIDR block this subnet carves its IPs from.

---

### Field 5: `IPv4 subnet CIDR block`
* **Exact Field Name:** `IPv4 subnet CIDR block`
* **Exact Values to Put:**
  * Subnet 1 (`2a`): `10.0.0.0/20`
  * Subnet 2 (`2b`): `10.0.16.0/20`
  * Subnet 3 (`2c`): `10.0.32.0/20`
* **Why We Put These Values:**
  * Each **`/20`** subnet contains **`4,096` total IPv4 addresses** (`4,091` usable after AWS reserves 5 IPs):
    * `10.0.0.0/20` → `10.0.0.0` – `10.0.15.255`
    * `10.0.16.0/20` → `10.0.16.0` – `10.0.31.255`
    * `10.0.32.0/20` → `10.0.32.0` – `10.0.47.255`
  * Notice we leave `10.0.48.0/20` reserved as buffer space before Private App Subnets start at `10.0.64.0/19`, keeping clean CIDR boundaries (powers of 2) so Network ACLs or routing rules can summarize `10.0.0.0/18` easily!
* **Everything You Need to Know About This Field:**
  * **Allowed Subnet Range:** Between **`/16`** and **`/28`** (`16` IPs total, only `11` usable!).
  * **AWS's 5 Reserved IPs (Guaranteed Interview Question):** In `10.0.0.0/20`, AWS permanently reserves:
    1. `10.0.0.0` — Network address
    2. `10.0.0.1` — VPC Router
    3. `10.0.0.2` — Amazon DNS Server (`VPC_CIDR + 2`)
    4. `10.0.0.3` — Reserved for future use
    5. `10.0.15.255` — Network broadcast address
  * **ALB IP Scaling Gotcha:** Every ALB automatically scales ENIs across your Public Subnets as traffic grows (AWS recommends at least `/27` with 8+ free IPs per AZ for ALB; `/20` guarantees an ALB or NLB never runs out of IPs).
  * **Immutable:** You cannot resize a subnet CIDR block after creation.
  * **Zero Overlap Rule:** Subnet CIDRs within the same VPC can never overlap.

---

### Field 6: `Tags` *(Optional — Best Practice)*
* **Exact Field Name:** `Tags`
* **Exact Value to Put:** Keep the auto-generated `Name` tag, and optionally click **Add new tag** → Key: `Tier`, Value: `public`.
* **Why We Put This Value:**
  * Automation tools (Terraform, AWS Config, Kubernetes AWS Load Balancer Controller, FinOps scripts) filter subnets by tags rather than hardcoded IDs.
  * *(Preview for EKS later: EKS requires `kubernetes.io/role/elb = 1` on public subnets so the Load Balancer Controller knows where to place internet-facing ALBs!)*

---

## Important Production Note: `Auto-assign public IPv4 address`
* After creating Public Subnets, people sometimes enable `Auto-assign public IPv4 address` on them.
* **In our High-Scale Traditional EC2 production architecture, leave `Auto-assign public IPv4` = `No` (Disabled) on ALL subnets (even Public Subnets)!**
  * Why? Only ALBs and NAT Gateways go in Public Subnets, and they allocate their own Elastic IPs / public ENIs automatically without needing subnet-level auto-assign public IPv4 (and you never want an accidentally misconfigured EC2 instance in a public subnet to auto-receive a public IPv4 address and incur `$3.65/mo` + security exposure!).

---

## Deep-Dive Q&A: Why Exactly 3 Public Subnets? (Why Not Less, Why Not More?)

The golden rule in AWS VPC design is: **1 Subnet per Tier per Availability Zone.**  
Since `us-east-2` (Ohio) has **3 Availability Zones** (`us-east-2a`, `us-east-2b`, `us-east-2c`), we create **3 Public Subnets** (`1 tier × 3 AZs = 3`). *(Combined with 3 Private App Subnets + 3 Isolated Data Subnets, our complete VPC will have 9 subnets total.)*

### 1. Why NOT Less Than 3? (1 or 2 Subnets)
* **Why 1 Public Subnet fails:**
  * **AWS blocks ALB creation:** Application Load Balancers strictly require at least **2 subnets in 2 different AZs**.
  * **Single Point of Failure:** 1 AZ = 1 data center complex. A fiber cut, power event, or cooling outage in that AZ takes your whole production site down.
* **Why 2 Public Subnets is second-best (budget option vs high-scale standard):**
  * 2 AZs works for cost-saving setups (2 NAT Gateways instead of 3 saves ~$32/mo), **but 3 AZs is the real-world high-scale standard** for 4 reasons:
    1. **AZ Failover Capacity Math:** If 1 AZ goes down in a **2-AZ** setup, you lose **50% of capacity** instantly—the remaining AZ takes 2× traffic and can crash unless you overprovision 100% extra headroom all the time. In a **3-AZ** setup, losing 1 AZ only removes **33% capacity** (distributed across 2 surviving AZs).
    2. **Odd-Number Quorum (`3` vs `2`):** Distributed/consensus workloads (EKS `etcd`, Kafka, ZooKeeper, Consul) require an odd majority (`2 of 3`) to avoid split-brain during network partitions.
    3. **Higher EC2 & Spot Capacity Pools:** Auto Scaling Groups and Karpenter get 3 separate physical EC2/Spot hardware pools instead of 2.
    4. **AZ Independence:** `us-east-2` has 3 AZs—using all 3 maximizes resilience at `$0` extra cost for subnets (subnets themselves are free!).

### 2. Why NOT More Than 3? (6, 9, or 12 Public Subnets)
* **An AWS Subnet is a routing & AZ boundary — NOT a folder for grouping apps:**
  * Putting 2 Public Subnets inside the *same* AZ (`us-east-2a`) gives **zero extra availability** (both die if `us-east-2a` goes down) and usually shares the exact same `0.0.0.0/0 → igw-xxx` route table.
* **What happens if you create unnecessary duplicate subnets in the same AZ:**
  1. **ALB Hard Limit:** An ALB can only attach **one subnet per AZ**—it literally cannot use a second Public Subnet in `us-east-2a`.
  2. **Wasted & Fragmented IP Space:** Every extra subnet wastes 5 AWS-reserved IPs and forces smaller CIDRs (`/22` instead of `/20`), increasing IP exhaustion risk later.
  3. **Unnecessary Complexity:** More route table associations, NACL rules, and Terraform variables to maintain without any security benefit (app-to-app isolation is enforced by **Security Groups**, not by splitting subnets!).
* **Only rare exception:** Large enterprises using an AWS Network Firewall / Palo Alto GWLB sometimes add a separate **Firewall Inspection Subnet** tier (`/28` per AZ) because those appliances require a *different route table* than ALB/NAT subnets—still following the "1 subnet per distinct routing tier per AZ" rule.

### 3. How to Check How Many AZs Any Region Has (Console, CLI & Terraform)
1. **AWS Console:**
   * On the **Create subnet** page, click the **`Availability Zone`** dropdown — it lists every enabled AZ in that region (e.g., `us-east-2a`, `us-east-2b`, `us-east-2c`).
   * Or go to **EC2 → Account attributes → Zones** (or **EC2 Global View**), which shows every **Availability Zone** (and physical **Zone ID** like `use2-az1`, `use2-az2`, `use2-az3`) separately from **Local Zones** / **Wavelength Zones**.
2. **AWS CLI (Fastest DevOps Check):**
   ```bash
   aws ec2 describe-availability-zones --region us-east-2 \
     --query "AvailabilityZones[?ZoneType=='availability-zone'].[ZoneName,ZoneId,State]" \
     --output table
   ```
   *(Try `--region us-east-1` to see 6 AZs, or `--region us-west-2` to see 4 AZs. Always filter `ZoneType=='availability-zone'` so Local Zones aren't mixed in!)*
3. **Terraform (Dynamic Production Lookup):**
   ```hcl
   data "aws_availability_zones" "available" {
     state = "available"
     filter {
       name   = "zone-type"
       values = ["availability-zone"]
     }
   }
   ```

### 4. VPC CIDR (`10.0.0.0/16`) vs. Subnet CIDR (`10.0.0.0/20`, `10.0.16.0/20`, `10.0.32.0/20`) — What They Mean & Rules
* **Mental Model:** Think of **`10.0.0.0/16`** as the **entire apartment building** (`65,536` IPs: `10.0.0.0` – `10.0.255.255`), and each **`/20` subnet** as **one floor** inside that building (`4,096` IPs each).
* **How the `/16` and `/20` bit math works (IPv4 = 32 bits = 4 octets × 8 bits):**
  * **`10.0.0.0/16`:** The first **16 bits** (`10.0.`) are locked as the VPC network prefix. The remaining `32 - 16 = 16` host bits vary from `0.0` to `255.255` ($2^{16} = 65,536$ IPs).
  * **`10.0.0.0/20`:** The first **20 bits** are locked (`16` bits for `10.0.` + `4` bits from the 3rd octet). The remaining `12` host bits give $2^{12} = 4,096$ IPs per subnet, jumping by **$16$** in the 3rd octet:
    * `10.0.0.0/20` → `10.0.0.0` – `10.0.15.255`
    * `10.0.16.0/20` → `10.0.16.0` – `10.0.31.255`
    * `10.0.32.0/20` → `10.0.32.0` – `10.0.47.255`
* **Why You CANNOT Write Random IPs Like `20.90.5.30/20` or `10.5.15.30/20`:**
  1. **`20.90.5.30/20` fails for 2 reasons:**
     * Outside your VPC (`10.0.` ≠ `20.90.`) — AWS rejects it immediately.
     * `20.90.x.x` is a **public internet IP range** (not RFC 1918 private space `10.0.0.0/8`, `172.16.0.0/12`, `192.168.0.0/16`), which would break routing to real internet servers in `20.90.x.x`.
  2. **`10.5.15.30/20` fails for 2 reasons:**
     * Outside your VPC (`10.5.x.x` is outside `10.0.0.0/16` because the 2nd octet is locked to `0`).
     * Invalid `/20` network boundary: all `12` host bits MUST be `0`, meaning the 4th octet must be **`.0`** (not `.30`) and the 3rd octet must be a **multiple of `16`** (`0, 16, 32, 48, 64...`, not `15`). `10.0.15.30` is a single host IP *inside* `10.0.0.0/20`, not a subnet start address.
* **Quick Subnet Size Cheat Sheet (3rd Octet Step Size):**
  * `/19` = `8,192` IPs (3rd octet steps by **`32`**: `0, 32, 64, 96, 128...`)
  * `/20` = `4,096` IPs (3rd octet steps by **`16`**: `0, 16, 32, 48, 64...`)
  * `/21` = `2,048` IPs (3rd octet steps by **`8`**: `0, 8, 16, ... 160, 168, 176...`)
  * `/24` = `256` IPs (3rd octet steps by **`1`**: `0, 1, 2, 3...`)

---

## Verification & Immediate Next Step

1. Enter all 3 Public Subnets (`voiceseek-prod-public-2a`, `2b`, `2c`) using **Add new subnet**.
2. Click **Create subnet** at the bottom right.
3. Verify all 3 subnets appear under **Subnets** with State = `Available` and `4091` Available IPv4 addresses each.
4. **Next Mini-Step (1.1d):** We will create the 3 **Private App Subnets** (`10.0.64.0/19`, `10.0.96.0/19`, `10.0.128.0/19`) where our EC2 Auto Scaling Groups live.
