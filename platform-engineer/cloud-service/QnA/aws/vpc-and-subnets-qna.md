# AWS VPC & Subnets — Deep-Dive Q&A (Production & Interview Guide)

**Topic:** Amazon VPC, CIDR Subnetting, Availability Zones & Multi-Tier Network Design  
**Cloud Provider:** AWS (`us-east-2` / Ohio reference, applicable to all regions)

---

## Q1: What is the difference between VPC IP (`10.0.0.0/16`) and Subnet IPs (`10.0.0.0/20`, `10.0.16.0/20`, `10.0.32.0/20`), what do they mean, and can I write any IP like `10.5.15.30/20` or `20.90.5.30/20`?

### Short Summary
* **VPC CIDR (`10.0.0.0/16`)** is your **entire virtual building** (`65,536` IPv4 addresses: `10.0.0.0` – `10.0.255.255`).
* **Subnet CIDRs (`/20`)** are **smaller slices (floors)** carved strictly *inside* that VPC (`4,096` IPv4 addresses per `/20` subnet).
* **No — you cannot write random IPs like `10.5.15.30/20` or `20.90.5.30/20`.** Every subnet CIDR must (1) sit strictly inside its parent VPC's CIDR, (2) use a valid network start boundary where all host bits equal `0`, (3) never overlap another subnet in the same VPC, and (4) come from private RFC 1918 IP space.

### Detailed Explanation

#### 1. How IPv4 & CIDR Notation (`/16` vs `/20`) Actually Work
An IPv4 address has **32 bits** split into **4 octets** of 8 bits each (`Octet1 . Octet2 . Octet3 . Octet4`).  
The number after `/` (the **prefix length**) tells you **how many leftmost bits are locked** as the network prefix. The remaining bits (`32 - prefix`) are **host bits** used for EC2s, ALBs, Pods, NAT Gateways, and RDS ENIs.

* **VPC (`10.0.0.0/16`):**
  * **Locked bits:** First **16 bits** = `10.0.` (`Octet1` + `Octet2` are fixed forever).
  * **Host bits:** `32 - 16 = 16` bits (`0.0` through `255.255`).
  * **Total IPs:** $2^{16} = \mathbf{65,536}$ IPv4 addresses (`10.0.0.0` → `10.0.255.255`).
  * **AWS VPC limit:** VPC IPv4 CIDRs must be between **`/16` (65,536 IPs)** and **`/28` (16 IPs)**, and the primary CIDR **cannot be resized** after creation.

* **Subnets (`10.0.0.0/20`, `10.0.16.0/20`, `10.0.32.0/20`):**
  * **Locked bits:** First **20 bits** (`16` bits from `10.0.` + `4` bits from `Octet3`).
  * **Host bits:** `32 - 20 = 12` bits (`4` remaining bits in `Octet3` + `8` bits in `Octet4`).
  * **Total IPs per `/20`:** $2^{12} = \mathbf{4,096}$ IPv4 addresses (`4,091` usable after AWS reserves 5).
  * **Why `Octet3` jumps by `16`:** With `4` host bits left in the 3rd octet, each `/20` block spans $2^4 = \mathbf{16}$ numbers in `Octet3`:
    * `10.0.0.0/20` → `10.0.0.0` to `10.0.15.255` (`0`..`15` = 16 blocks)
    * `10.0.16.0/20` → `10.0.16.0` to `10.0.31.255` (`16`..`31` = 16 blocks)
    * `10.0.32.0/20` → `10.0.32.0` to `10.0.47.255` (`32`..`47` = 16 blocks)

#### 2. Why `20.90.5.30/20` Fails (2 Reasons)
1. **Outside the VPC CIDR:** Your VPC locked the first 16 bits to `10.0.`. `20.90.x.x` does not belong to `10.0.0.0/16`, so AWS rejects it immediately.
2. **Public Internet IP Space (Not RFC 1918 Private):** `20.90.x.x` is a real public internet block (owned by Microsoft Azure). Inside a VPC you must only use private **RFC 1918** blocks:
   * `10.0.0.0/8` (`10.0.0.0` – `10.255.255.255`) — most common in production
   * `172.16.0.0/12` (`172.16.0.0` – `172.31.255.255`) — AWS Default VPC uses `172.31.0.0/16`
   * `192.168.0.0/16` (`192.168.0.0` – `192.168.255.255`)
   * *Why?* If you put public IPs inside your VPC, your servers cannot reach real internet services that own those IPs.

#### 3. Why `10.5.15.30/20` Fails (2 Reasons)
1. **Outside the VPC CIDR:** The 2nd octet is `5` (`10.5.x.x`), which is outside `10.0.0.0/16` (valid IPs in `10.0.0.0/16` always start with `10.0.`).
2. **Invalid `/20` Network Start Boundary:** Even if your VPC were `10.5.0.0/16`, `10.5.15.30/20` is illegal because in a subnet CIDR, **all host bits must be `0`**:
   * `Octet4` must be **`.0`** (cannot be `.30`).
   * `Octet3` for a `/20` must be a **multiple of `16`** (`0, 16, 32, 48, 64, 80...`, cannot be `15`).
   * `10.0.15.30` is actually an individual host IP *inside* `10.0.0.0/20`, not a subnet block!

#### 4. Quick Subnet Size Cheat Sheet (3rd Octet Jump Sizes)
| CIDR | Total IPs | Usable IPs in AWS (`-5`) | 3rd Octet Step Size | Typical Production Use |
| :--- | :--- | :--- | :--- | :--- |
| `/19` | `8,192` | `8,187` | **`32`** (`0, 32, 64, 96, 128...`) | Private App Subnets / EKS Worker & Pod Subnets |
| `/20` | `4,096` | `4,091` | **`16`** (`0, 16, 32, 48, 64...`) | Public Subnets (ALB/NAT) or large App Subnets |
| `/21` | `2,048` | `2,043` | **`8`** (`0, 8, 16, ... 160, 168, 176...`) | Isolated Data Subnets (RDS, RDS Proxy, ElastiCache) |
| `/24` | `256` | `251` | **`1`** (`0, 1, 2, 3...`) | Small service/firewall subnets (avoid for EKS Pods!) |

### Common Gotchas & Interview Takeaways
* **AWS's 5 Reserved IPs per Subnet:** In `10.0.0.0/20`, AWS reserves `.0` (network), `.1` (VPC router), `.2` (Amazon DNS), `.3` (future use), and `.15.255` (broadcast). So a `/24` has `251` usable IPs, not `254`.
* **Never Overlap Across Environments:** If `prod` uses `10.0.0.0/16`, give `staging` `10.1.0.0/16` and `dev` `10.2.0.0/16` so VPC Peering or Transit Gateway never suffers IP collisions.

---

## Q2: Why create exactly 3 Public Subnets across `us-east-2a`, `2b`, `2c` — why not less (`1` or `2`), and why not more (`6`, `9`, `12`)?

### Short Summary
AWS follows the golden rule: **1 Subnet per Tier per Availability Zone.** Ohio (`us-east-2`) has **3 AZs**, so `1 Public Tier × 3 AZs = 3 Public Subnets`.

### Detailed Explanation
* **Why NOT 1 Public Subnet:**
  * AWS **blocks ALB creation** unless you provide at least **2 subnets in 2 different AZs**.
  * 1 AZ = single point of failure (one data-center power/fiber event takes down production).
* **Why 3 Is Better Than 2 in High-Scale Production:**
  * **AZ Failover Capacity Math:** In a 2-AZ setup, losing 1 AZ destroys **50%** of capacity (remaining AZ gets 2× load). In a 3-AZ setup, losing 1 AZ only drops **33%** of capacity across 2 surviving AZs.
  * **Odd-Number Quorum:** Consensus systems (`etcd`, Kafka, ZooKeeper, Consul) need a `2 of 3` majority to prevent split-brain; `2` AZs cannot break a tie.
  * **EC2/Spot Capacity Pools:** ASGs and Karpenter get 3 independent hardware pools.
  * *(Note: 2 AZs is mainly used as a budget optimization to pay for 2 NAT Gateways instead of 3.)*
* **Why NOT More Than 3 Public Subnets (e.g., 6 or 9):**
  * A subnet is a **routing + AZ boundary**, NOT a folder for grouping apps.
  * Two Public Subnets in the *same* AZ (`us-east-2a`) share the exact same physical failure domain and IGW route (`0.0.0.0/0 → igw-xxx`), giving **zero extra availability**, wasting 5 IPs each, fragmenting CIDR space, and adding route/NACL complexity.
  * An ALB can only attach **1 subnet per AZ** anyway. (App-to-app isolation is handled by **Security Groups**, not extra subnets.)
  * *Rare exception:* Dedicated **Firewall Inspection Subnets** (`/28` per AZ) for AWS Network Firewall/GWLB because they require a distinct route table.

---

## Q3: How do I know how many Availability Zones a region (like Ohio / `us-east-2`) has?

### Short Summary
Check the **`Availability Zone`** dropdown on `Create subnet` (or **EC2 → Account attributes → Zones**), query `aws ec2 describe-availability-zones`, or use Terraform's `data "aws_availability_zones"` source.

### Detailed Explanation
1. **AWS Console:**
   * Look at the **`Availability Zone`** dropdown while creating a subnet (shows e.g. `us-east-2a (use2-az1)`, `us-east-2b (use2-az2)`, `us-east-2c (use2-az3)`).
   * Or open **EC2 → Account attributes → Zones** (shows Availability Zones separately from Local Zones / Wavelength Zones, plus physical **Zone IDs**).
2. **AWS CLI:**
   ```bash
   aws ec2 describe-availability-zones --region us-east-2 \
     --query "AvailabilityZones[?ZoneType=='availability-zone'].[ZoneName,ZoneId,State]" \
     --output table
   ```
   *(Always filter `ZoneType=='availability-zone'` so Local Zones aren't counted. For comparison: `us-east-2` = 3 AZs, `us-west-2` = 4 AZs, `us-east-1` = 6 AZs.)*
3. **Terraform (Real-World Dynamic Lookup):**
   ```hcl
   data "aws_availability_zones" "available" {
     state = "available"
     filter {
       name   = "zone-type"
       values = ["availability-zone"]
     }
   }
   ```
   * **Interview Gotcha:** Logical AZ names (`us-east-2a`) are mapped randomly per AWS account to physical AZ IDs (`use2-az1`). Only the **Zone ID** (`use2-az1`) is identical across different AWS accounts.
