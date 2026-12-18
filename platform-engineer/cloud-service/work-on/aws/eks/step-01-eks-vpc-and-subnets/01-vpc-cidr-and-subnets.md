# EKS Step 1 — Mini-Step 1.1: Create EKS VPC (`10.10.0.0/16`) & 9 Multi-AZ Subnets

**Folder:** `eks/step-01-eks-vpc-and-subnets/`  
**Cost:** `$0.00` (VPC & Subnets are free; NAT/Endpoints come in 1.2–1.3)  
**Where to Go:** `Alt+S` → **`VPC`** → **`Your VPCs`** → **`Create VPC`** (or Terraform module `vpc`)  
**Previous:** [`../step-00-budget-and-prereqs/02-install-eks-cli-tools.md`](../step-00-budget-and-prereqs/02-install-eks-cli-tools.md)  
**Next:** [`02-subnet-tags-and-nat-gateway.md`](./02-subnet-tags-and-nat-gateway.md)

---

## 1. Quick Reference Table (Every Field)

| # | Exact Field / Subnet | Value to Put | Why / IP Count | Cost |
|---|---|---|---|---|
| 1 | **VPC Name tag** | `voiceseek-eks-vpc` | Cleanly distinct from EC2 VPC | `$0.00` |
| 2 | **IPv4 CIDR block** | **`10.10.0.0/16`** | `65,536` IPs — zero overlap with EC2 `10.0.0.0/16` | `$0.00` |
| 3 | **DNS resolution & DNS hostnames** | **Both `Enabled`** | Mandatory for EKS Private Endpoint & PrivateLink DNS | `$0.00` |
| 4 | **Public Subnets (`2a`, `2b`, `2c`)** | `10.10.0.0/20`, `10.10.16.0/20`, `10.10.32.0/20` | `4,091` IPs each (ALB & NAT GW) | `$0.00` |
| 5 | **Private EKS Node/Pod Subnets (`2a`, `2b`, `2c`)** | `10.10.64.0/19`, `10.10.96.0/19`, `10.10.128.0/19` | **`8,187` IPs each** (prevents VPC CNI IP exhaustion!) | `$0.00` |
| 6 | **Isolated Data Subnets (`2a`, `2b`, `2c`)** | `10.10.160.0/21`, `10.10.168.0/21`, `10.10.176.0/21` | `2,043` IPs each (RDS + ElastiCache only) | `$0.00` |

---

## 2. Field-by-Field Deep Explanation

### Why `/19` Private Subnets Are Critical in EKS
* **AWS VPC CNI** assigns a real **VPC IP address to every single Pod** (not just every Node!). Small `/24` subnets (`251` IPs) exhaust instantly once Karpenter scales Pods + DaemonSets (`kube-proxy`, `aws-node`, `fluent-bit`, `csi-node`).
* `/19` (`8,187` usable IPs × 3 AZs = **`24,561` Pod/Node IPs**) prevents the #1 real-world EKS outage (**IP exhaustion**).

### Why `10.10.0.0/16` Instead of `10.0.0.0/16`
* Never reuse CIDRs if you ever peer VPCs or connect via Transit Gateway / VPN. Non-overlapping CIDRs are standard enterprise networking hygiene.

---

## 3. Verification & Next Step
Confirm `voiceseek-eks-vpc` has **DNS resolution = Enabled**, **DNS hostnames = Enabled**, and all **9 subnets** across `us-east-2a/b/c`, then proceed to **[`02-subnet-tags-and-nat-gateway.md`](./02-subnet-tags-and-nat-gateway.md)**.
