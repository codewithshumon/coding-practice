# Step 1 — Mini-Step 1.1a: Create the Base VPC (`Create VPC` Screen Deep Dive)

**AWS Console Path:** `VPC → Your VPCs → Create VPC` (`us-east-2` / Ohio)  
**Parent Runbook:** [voiceseek-ec2-complete-runbook.md](../voiceseek-ec2-complete-runbook.md) (`Step 1 — Sub-part 1.1`)  
**Purpose:** Provision the isolated virtual network container (`voiceseek-prod-vpc`) before building our 3-tier subnets (Public, Private App, Isolated Data), Internet Gateway, NAT Gateways, and VPC Endpoints.

---

## Quick Reference Table (Fields 1 – 7)

| # | Exact AWS Console Field Name | Value to Select / Enter | Cost Impact | Can Be Changed Later? |
| :--- | :--- | :--- | :--- | :--- |
| **1** | `Resources to create` | `VPC only` | `$0` | N/A (wizard choice) |
| **2** | `Name tag - optional` | `voiceseek-prod-vpc` | `$0` | Yes (anytime) |
| **3** | `IPv4 CIDR block` | `IPv4 CIDR manual input` | `$0` | No (for primary CIDR) |
| **4** | `IPv4 CIDR` | `10.0.0.0/16` | `$0` | **No** (can only add secondary CIDRs) |
| **5** | `IPv6 CIDR block` | `No IPv6 CIDR block` | `$0` | Yes (can attach IPv6 later) |
| **6** | `Tenancy` | `Default` | `$0` | Partial (Dedicated → Default via CLI only; Default → Dedicated not allowed) |
| **7** | `VPC encryption control ($)` | `None` | `$0` *(others cost extra)* | Yes (anytime) |

---

## Field-by-Field Deep Dive (With Production & Interview Details)

### Field 1 (Context): `Resources to create`
* **Exact Value:** `VPC only`
* **Why This Value:**
  * Selecting `VPC and more` auto-creates a generic 2-tier layout (Public + Private subnets) and hides the wiring.
  * Our production architecture uses a **3-tier network** (**Public**, **Private App**, and **Isolated Data** subnets) across 3 AZs. Selecting `VPC only` lets us build every tier cleanly and explicitly—which is also essential for learning how subnets, route tables, IGW, and NAT Gateways actually connect.

---

### Field 2: `Name tag - optional`
* **Exact Field Name:** `Name tag - optional`
* **Exact Value to Put:**
  ```text
  voiceseek-prod-vpc
  ```
* **Why We Put This Value:**
  * AWS identifies resources internally by random IDs (e.g., `vpc-0a1b2c3d4e5f`). Setting the `Name` tag to `voiceseek-prod-vpc` makes it immediately identifiable in the AWS Console, CloudWatch, VPC Flow Logs, Terraform state, and CLI queries.
  * Follows the standard enterprise naming convention: `<project>-<environment>-<resource-type>` (`voiceseek-prod-vpc`). This prevents accidentally deleting or modifying staging/dev resources when working in production.
* **Everything You Need to Know About This Field:**
  * **What it actually creates:** Under the hood, AWS does not have a "VPC name" property—this field simply attaches a tag with Key = `Name` (case-sensitive, capital `N`) and Value = `voiceseek-prod-vpc`.
  * **Real-World Tagging Strategy:** In enterprise AWS environments, teams also add tags like `Environment=prod`, `Owner=platform-team`, `ManagedBy=terraform`, and `CostCenter=voiceseek` for FinOps cost allocation and IAM tag-based access control (ABAC).
  * **Mutability:** Safe to rename/edit anytime with zero downtime.

---

### Field 3: `IPv4 CIDR block`
* **Exact Field Name:** `IPv4 CIDR block`
* **Exact Value to Put:** `IPv4 CIDR manual input`
* **Why We Put This Value:**
  * We are creating a single standalone production VPC and manually assigning `10.0.0.0/16`.
  * The alternative option (`IPAM-allocated IPv4 CIDR block`) requires **Amazon VPC IP Address Manager (IPAM)** to be pre-configured across an AWS Organization.
* **Everything You Need to Know About This Field:**
  * **When `IPAM` is used in large enterprises:** When a company runs 50–500 AWS accounts (or connects AWS VPCs via Transit Gateway / VPN to on-premise data centers), overlapping IP ranges (e.g., two VPCs both using `10.0.0.0/16`) break peering and routing. Large platform teams use **AWS IPAM** to automatically carve out non-overlapping CIDR blocks from a central pool.
  * **Cost note:** Manual CIDR input is **$0**. AWS IPAM Advanced tier charges per active IP address managed per hour.

---

### Field 4: `IPv4 CIDR`
* **Exact Field Name:** `IPv4 CIDR`
* **Exact Value to Put:**
  ```text
  10.0.0.0/16
  ```
* **Why We Put This Value:**
  * A `/16` block gives **`65,536` total IPv4 addresses** (`10.0.0.0` – `10.0.255.255`), which is the largest VPC CIDR size AWS allows.
  * That gives plenty of address space to cleanly slice into **9 subnets across 3 Availability Zones** (`3 Public /20`, `3 Private App /19`, `3 Isolated Data /21`) while still leaving `10.0.192.0/18` (`16,384` IPs) completely free for future tiers (e.g., EKS nodes, VPN/Transit Gateway attachments, or internal ALBs).
* **Everything You Need to Know About This Field:**
  * **Allowed AWS Range:** AWS enforces VPC IPv4 CIDR blocks between **`/16` (65,536 IPs)** and **`/28` (16 IPs)**.
  * **RFC 1918 Private IP Ranges (Interview Favorite):** Always use standard private IPv4 ranges inside VPCs:
    * `10.0.0.0/8` (`10.x.x.x`) — most common in production
    * `172.16.0.0/12` (`172.16.x.x` – `172.31.x.x`) — AWS Default VPC uses `172.31.0.0/16`
    * `192.168.0.0/16` (`192.168.x.x`)
    * *(Using public/routable IPs inside a VPC causes routing conflicts if your servers ever need to reach those real internet IPs.)*
  * **CRITICAL GOTCHA — Primary CIDR is Immutable:** Once you click **Create VPC**, you **cannot resize, shrink, or change** `10.0.0.0/16`. If you pick a tiny `/24` (256 IPs) and run out of IPs later, you either have to attach a secondary CIDR block or rebuild and migrate the entire VPC!
  * **AWS Reserved IPs per Subnet:** Remember that in **every subnet** you create later, AWS permanently reserves **5 IP addresses** (`.0` network address, `.1` VPC router, `.2` Amazon DNS, `.3` future use, `.255`/last broadcast address).
  * **Multi-Account Rule:** Never peer two VPCs with overlapping CIDRs. If you later create a `staging` VPC that needs VPC Peering or Transit Gateway access to `prod`, give staging a different CIDR like `10.1.0.0/16`.

---

### Field 5: `IPv6 CIDR block`
* **Exact Field Name:** `IPv6 CIDR block`
* **Exact Value to Put:** `No IPv6 CIDR block`
* **Why We Put This Value:**
  * Keeps our initial network routing, Security Groups, NACLs, and troubleshooting clean and focused on IPv4 while learning and deploying the 3-tier architecture.
  * You can still attach an IPv6 CIDR block to an existing VPC later without recreating anything.
* **Everything You Need to Know About This Field:**
  * **The 3 IPv6 Options Explained:**
    1. `No IPv6 CIDR block`: IPv4-only VPC (standard for most learning/mid-size setups).
    2. `Amazon-provided IPv6 CIDR block`: AWS assigns a free globally unique **`/56`** IPv6 block (and `/64` per subnet).
    3. `IPAM-allocated` / `IPv6 CIDR owned by me` (BYOIP): Used by telcos/enterprises bringing their own registered IPv6 space.
  * **Why Real-World Teams Sometimes Add IPv6 (Dual-Stack):**
    * **Cost savings on Public IPv4:** Since February 2024, AWS charges **$0.005/hr (~$3.65/mo)** for *every* public IPv4 address (even attached ones, like ALBs or NAT Gateways). IPv6 addresses are **$0.00**.
    * **No NAT Gateway needed for IPv6 outbound:** Dual-stack private instances can reach IPv6 internet endpoints through a free **Egress-Only Internet Gateway (EIGW)** instead of a paid NAT Gateway (though reaching IPv4-only APIs like some webhooks still requires NAT64/NAT Gateway).
    * **Note:** IPv6 addresses in AWS are **publicly routable** (there is no private NAT in IPv6), so Security Groups and EIGW are what keep private subnets unreachable from inbound internet traffic.

---

### Field 6: `Tenancy`
* **Exact Field Name:** `Tenancy`
* **Exact Value to Put:** `Default`
* **Why We Put This Value:**
  * `Default` tenancy runs your EC2 instances on AWS's standard multi-tenant hypervisor hardware (Nitro System), which gives full hardware isolation at normal on-demand/Spot/Savings-Plan pricing.
  * Choosing `Dedicated` forces *every* EC2 instance launched in this VPC onto single-tenant physical hardware dedicated solely to your AWS account—which is dramatically more expensive and completely unnecessary here.
* **Everything You Need to Know About This Field:**
  * **Options:**
    * **`Default`:** Shared underlying physical host (still isolated via AWS Nitro hypervisor), lowest cost, supports all instance types (including `t3`/`t4g` burstable instances and Spot!).
    * **`Dedicated`:** Single-tenant physical host per instance. Adds a **$2/hour (~$1,460/month)** per-region dedicated fee *plus* higher per-instance hourly rates, and **disables** `t3`/`t4g` burstable instances and Spot capacity!
  * **When `Dedicated` Is Used in Real Production:** Only when strict regulatory compliance (certain government, defense, healthcare, or per-socket software licensing like older Oracle/SQL Server BYOL rules) legally mandates zero shared physical hardware.
  * **Gotcha:** Even if you pick `Default` at the VPC level, you can still launch a *single* Dedicated Instance or Dedicated Host if ever needed—but if you pick `Dedicated` at the VPC level, **every** instance in the VPC is forced to be Dedicated (and you cannot switch a VPC from `Default` to `Dedicated` after creation!).

---

### Field 7: `VPC encryption control ($)`
* **Exact Field Name:** `VPC encryption control ($)`
* **Exact Value to Put:** `None`
* **Why We Put This Value:**
  * Look at the **`($)`** and warning *"Additional charges apply"* right on the console: VPC Encryption Control is a paid compliance/auditing feature (~$0.05/hour per VPC + per-GB/ENI charges depending on mode/region).
  * Modern AWS Nitro instances (`t3`, `c7g`, `m6g`, etc.) **already encrypt all VPC traffic in transit automatically at the hardware layer** between Nitro instances, and our application layer already enforces **TLS 1.3** (ALB/CloudFront HTTPS, `sslmode=require` to RDS, TLS to ElastiCache).
* **Everything You Need to Know About This Field:**
  * **What the 3 Modes Do:**
    1. **`None`:** Standard VPC behavior (no extra VPC Encryption Control fee; Nitro hardware encryption + application TLS still protect traffic).
    2. **`Monitor mode`:** Audits and generates Flow Log/status visibility showing whether traffic inside the VPC is unencrypted vs encrypted-in-transit without blocking anything.
    3. **`Enforce mode`:** Actively **blocks** non-encrypted network paths/non-Nitro instances that cannot guarantee hardware-level encryption in transit inside the VPC.
  * **When Enterprises Use It:** Highly regulated financial, healthcare, or defense workloads (PCI-DSS / FedRAMP) that must prove to auditors that *all* east-west VPC traffic is hardware-encrypted or blocked—never needed for standard SaaS production or learning labs.

---

## Verification & Immediate Next Step (Right After Clicking `Create VPC`)

Once you click **Create VPC**, AWS creates `voiceseek-prod-vpc`, and **one critical setting is OFF by default** for manually created VPCs:
* By default, **`Enable DNS hostnames`** is **`Disabled`**!
* Without `Enable DNS hostnames = Enabled`, **RDS**, **ALB**, **ElastiCache**, and **PrivateLink VPC Endpoints** cannot resolve private DNS names inside your VPC.
* So right after creating the VPC, we will click **Actions → Edit VPC settings** and check **Enable DNS hostnames** before creating our 3-tier subnets!
