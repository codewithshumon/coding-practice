# EKS Step 1 — Mini-Step 1.1: Create EKS VPC (`10.10.0.0/16`) & 9 Multi-AZ Subnets

**Phase:** 1 (AWS Console + CLI) | **Folder:** `eks/step-01-eks-vpc-and-subnets/`  
**Cost:** **`$0.00`** (VPC & Subnets are free; NAT/Endpoints come in 1.2–1.3)  
**Where to Go in AWS Console:** Press **`Alt+S`** → type **`VPC`** → Left sidebar **`Your VPCs`** → **`Create VPC`** (select **`VPC only`** so you control every CIDR explicitly!)  
**Previous:** [`../step-00-budget-and-prereqs/02-install-eks-cli-tools.md`](../step-00-budget-and-prereqs/02-install-eks-cli-tools.md)  
**Next:** [`02-subnet-tags-and-nat-gateway.md`](./02-subnet-tags-and-nat-gateway.md)

---

## 1. Quick Reference Table — Base VPC (`Create VPC`)

| # | Exact Console Field Name | Exact Value to Put | Cost Impact | Mutability |
|---|---|---|---|---|
| 1 | **Resources to create** | **`VPC only`** | `$0.00` | N/A |
| 2 | **Name tag** | **`voiceseek-eks-vpc`** | `$0.00` | Mutable |
| 3 | **IPv4 CIDR block** | **`IPv4 CIDR manual input`** → **`10.10.0.0/16`** | `$0.00` | Immutable (can add secondary CIDRs) |
| 4 | **IPv6 CIDR block** | **`No IPv6 CIDR block`** *(lab; optional in prod)* | `$0.00` | Mutable |
| 5 | **Tenancy** | **`Default`** | `$0.00` | Immutable (`Dedicated` costs extra) |

After creating the VPC, click **`Actions → Edit VPC settings`**:
- **Enable DNS resolution:** **`Checked (Enabled)`**
- **Enable DNS hostnames:** **`Checked (Enabled)`**

---

## 2. Quick Reference Table — `9` Subnets (`Subnets → Create subnet`)

| # | Subnet Name | Availability Zone | IPv4 CIDR Block | Usable IPs | Tier |
|---|---|---|---|---|---|
| 1 | `voiceseek-eks-public-2a` | `us-east-2a` | `10.10.0.0/20` | `4,091` | Public (ALB & NAT) |
| 2 | `voiceseek-eks-public-2b` | `us-east-2b` | `10.10.16.0/20` | `4,091` | Public (ALB) |
| 3 | `voiceseek-eks-public-2c` | `us-east-2c` | `10.10.32.0/20` | `4,091` | Public (ALB) |
| 4 | `voiceseek-eks-private-app-2a` | `us-east-2a` | **`10.10.64.0/19`** | **`8,187`** | EKS Nodes & Pods |
| 5 | `voiceseek-eks-private-app-2b` | `us-east-2b` | **`10.10.96.0/19`** | **`8,187`** | EKS Nodes & Pods |
| 6 | `voiceseek-eks-private-app-2c` | `us-east-2c` | **`10.10.128.0/19`** | **`8,187`** | EKS Nodes & Pods |
| 7 | `voiceseek-eks-data-2a` | `us-east-2a` | `10.10.160.0/21` | `2,043` | Isolated Data (RDS/Valkey) |
| 8 | `voiceseek-eks-data-2b` | `us-east-2b` | `10.10.168.0/21` | `2,043` | Isolated Data (RDS/Valkey) |
| 9 | `voiceseek-eks-data-2c` | `us-east-2c` | `10.10.176.0/21` | `2,043` | Isolated Data (RDS/Valkey) |

*(Enable **Auto-assign public IPv4 address** ONLY on the 3 **Public** subnets; leave it **Disabled** on Private App & Data!)*

---

## 3. Field-by-Field Deep Explanation

### Field: `IPv4 CIDR block` → `10.10.0.0/16`
* **Why:** Non-overlapping range from EC2's `10.0.0.0/16` (`65,536` total IPs).
* **Everything You Need to Know:** In enterprise environments where VPCs peer or connect via Transit Gateway/VPN, overlapping CIDRs break routing completely.

### Field: `Enable DNS resolution` & `Enable DNS hostnames` → `Enabled`
* **Why:** Mandatory for EKS private API endpoints, PrivateLink VPC endpoints, and RDS DNS resolution inside the VPC.
* **Everything You Need to Know:** If left unchecked, worker nodes fail to join the cluster (`node creation failed`)!

### Field: `/19` Private App Subnets (`8,187` usable IPs per AZ)
* **Why:** **AWS VPC CNI assigns a real VPC IP to every single Pod** (not just each EC2 Node!).
* **Everything You Need to Know:** Small `/24` subnets (`251` IPs) trigger the **#1 real-world EKS outage (IP exhaustion)** once Karpenter scales Pods + DaemonSets (`aws-node`, `kube-proxy`, `ebs-csi-node`, `fluent-bit`). With `3 × /19`, you have **`24,561` Pod/Node IPs** available!

---

## 4. Verification & Immediate Next Step
1. Confirm `voiceseek-eks-vpc` shows **DNS resolution = Enabled**, **DNS hostnames = Enabled**, and **`9` subnets** created across `us-east-2a/b/c`.
2. Proceed to **[`02-subnet-tags-and-nat-gateway.md`](./02-subnet-tags-and-nat-gateway.md)**.
