# EKS Step 1 — Mini-Step 1.2: Subnet Discovery Tags, IGW, NAT Gateway & Route Tables

**Phase:** 1 (AWS Console + CLI) | **Folder:** `eks/step-01-eks-vpc-and-subnets/`  
**Cost:** **`~$0.045/hr`** (`1` NAT Gateway for lab; paid production deploys `3` NAT GWs — `1` per AZ!)  
**Where to Go in AWS Console:** **`VPC`** → **`Subnets`** (`Actions → Manage tags`), **`Internet Gateways`**, **`NAT Gateways`**, **`Route Tables`**  
**Previous:** [`01-vpc-cidr-and-subnets.md`](./01-vpc-cidr-and-subnets.md)  
**Next:** [`03-vpc-endpoints-and-flow-logs.md`](./03-vpc-endpoints-and-flow-logs.md)

---

## 1. Mandatory EKS Subnet Discovery Tags

| Subnet Group | Exact Tag Key | Exact Tag Value | Cost | Mutability |
|---|---|---|---|---|
| **Public (`2a`, `2b`, `2c`)** | `kubernetes.io/role/elb` | **`1`** | `$0.00` | Mutable |
| **Private App (`2a`, `2b`, `2c`)** | `kubernetes.io/role/internal-elb` | **`1`** | `$0.00` | Mutable |
| **Private App (`2a`, `2b`, `2c`)** | `karpenter.sh/discovery` | **`voiceseek-eks-prod`** | `$0.00` | Mutable |
| **Public + Private App** | `kubernetes.io/cluster/voiceseek-eks-prod` | **`shared`** | `$0.00` | Mutable |

*(Do **NOT** add any `kubernetes.io/*` or `karpenter.sh/*` tags to the `3` **Isolated Data Subnets**!)*

---

## 2. Gateways & Route Tables Quick Reference

| # | Resource | Exact Name | Exact Config / Value | Cost Impact |
|---|---|---|---|---|
| 1 | **Internet Gateway** | `voiceseek-eks-igw` | Attach to `voiceseek-eks-vpc` | `$0.00` |
| 2 | **NAT Gateway** | `voiceseek-eks-nat-2a` | Subnet: **`voiceseek-eks-public-2a`** · Connectivity: **`Public`** · Click **`Allocate Elastic IP`** | **`~$0.045/hr`** + `$0.045/GB` |
| 3 | **Public Route Table** | `voiceseek-eks-public-rt` | Route: **`0.0.0.0/0 → voiceseek-eks-igw`** · Associate **3 Public Subnets** | `$0.00` |
| 4 | **Private App Route Table** | `voiceseek-eks-private-app-rt` | Route: **`0.0.0.0/0 → voiceseek-eks-nat-2a`** · Associate **3 Private App Subnets** | `$0.00` |
| 5 | **Isolated Data Route Table** | `voiceseek-eks-data-rt` | **`10.10.0.0/16 → local` ONLY** (NO internet!) · Associate **3 Data Subnets** | `$0.00` |

---

## 3. Field-by-Field Deep Explanation

### Tag: `kubernetes.io/role/elb = 1` & `internal-elb = 1`
* **Why:** **AWS Load Balancer Controller** reads these exact tags to decide where to place internet-facing vs. internal ALBs automatically from Kubernetes `Ingress` manifests.
* **Everything You Need to Know:** Missing `role/elb = 1` causes `Ingress` creation to stall forever with empty `ADDRESS` and event `couldn't auto-discover subnets`.

### Tag: `karpenter.sh/discovery = voiceseek-eks-prod`
* **Why:** **Karpenter** discovers which private subnets to launch Worker Nodes into without hardcoding `subnet-xxx` IDs.
* **Everything You Need to Know:** Putting this tag on Public subnets by mistake would launch private worker nodes into Public subnets!

### `NAT Gateway` (1 vs. 3)
* **Why 1 in Lab:** Saves `~$64/mo` during learning (`1 × $0.045/hr`).
* **Everything You Need to Know:** Production runs **1 NAT Gateway per AZ** so losing AZ `us-east-2a` cannot cut egress for nodes in `2b`/`2c`, and removes cross-AZ NAT transfer fees.

---

## 4. Verification & Immediate Next Step
1. Confirm **9/9 subnets** are explicitly associated with the 3 route tables (0 left on default main RT).
2. Confirm `voiceseek-eks-nat-2a` status is **`Available`**.
3. Proceed to **[`03-vpc-endpoints-and-flow-logs.md`](./03-vpc-endpoints-and-flow-logs.md)**.
