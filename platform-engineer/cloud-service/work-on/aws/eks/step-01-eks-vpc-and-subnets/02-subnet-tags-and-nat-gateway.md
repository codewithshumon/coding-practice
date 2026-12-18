# EKS Step 1 — Mini-Step 1.2: Subnet Discovery Tags, IGW, NAT Gateway & Route Tables

**Folder:** `eks/step-01-eks-vpc-and-subnets/`  
**Cost:** **`~$0.045/hr`** (`1` NAT Gateway for lab; paid production uses `3` NAT GWs = 1 per AZ for AZ-failure isolation!)  
**Where to Go:** `Alt+S` → **`VPC`** → **`Subnets` / `Internet Gateways` / `NAT Gateways` / `Route Tables`**  
**Previous:** [`01-vpc-cidr-and-subnets.md`](./01-vpc-cidr-and-subnets.md)  
**Next:** [`03-vpc-endpoints-and-flow-logs.md`](./03-vpc-endpoints-and-flow-logs.md)

---

## 1. Quick Reference Table (Mandatory EKS Subnet Tags!)

| Subnet Group | Exact Tag Key | Exact Tag Value | Why Mandatory |
|---|---|---|---|
| **Public (`2a/2b/2c`)** | `kubernetes.io/role/elb` | **`1`** | AWS Load Balancer Controller discovers subnets for **internet-facing ALBs**. |
| **Private App (`2a/2b/2c`)** | `kubernetes.io/role/internal-elb` | **`1`** | Discovers subnets for **internal ALBs**. |
| **Private App (`2a/2b/2c`)** | `karpenter.sh/discovery` | **`voiceseek-eks-prod`** | **Karpenter** discovers which private subnets to launch Worker Nodes into! |
| **Public + Private App** | `kubernetes.io/cluster/voiceseek-eks-prod` | **`shared`** | Required by legacy/compatibility AWS integrations & LBC discovery. |

*(Never put `kubernetes.io/role/elb` or `karpenter.sh/discovery` on **Isolated Data Subnets**!)*

---

## 2. Gateways & Route Tables

| Component | Name | Target / Association |
|---|---|---|
| **Internet Gateway** | `voiceseek-eks-igw` | Attached to `voiceseek-eks-vpc` |
| **NAT Gateway** | `voiceseek-eks-nat-2a` | Placed in **`public-2a`** with new Elastic IP (`~$0.045/hr`; `3` NAT GWs in paid prod!) |
| **Public RT** | `voiceseek-eks-public-rt` | `0.0.0.0/0 → voiceseek-eks-igw` (3 Public Subnets) |
| **Private App RT** | `voiceseek-eks-private-app-rt` | `0.0.0.0/0 → voiceseek-eks-nat-2a` (3 Private App Subnets) |
| **Isolated Data RT** | `voiceseek-eks-data-rt` | `10.10.0.0/16 → local` ONLY (3 Data Subnets) |

---

## 3. Gotchas & Interview Takeaways
* **Missing `kubernetes.io/role/elb = 1`:** Your Kubernetes `Ingress` will sit stuck forever with empty `ADDRESS` and event `couldn't auto-discover subnets`!
* **Single NAT vs. 3 NATs:** Lab uses `1` NAT GW (`~$32/mo`) to save cost; production deploys `1` NAT GW **per AZ** so an AZ outage cannot drop worker egress in healthy AZs (and eliminates cross-AZ NAT data charges `$0.01/GB`).

---

## 4. Verification & Next Step
Confirm all 3 Route Tables have explicit subnet associations and tags match verbatim, then go to **[`03-vpc-endpoints-and-flow-logs.md`](./03-vpc-endpoints-and-flow-logs.md)**.
