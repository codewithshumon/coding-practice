# CIDR, Subnetting & Cloud Routing

## Short Summary (TL;DR)
* **What it is:** The IP addressing and routing math behind every **VPC, VNet, Kubernetes Pod/Service CIDR, and Hub-and-Spoke network**—controlling how many IPs each subnet gets and how packets travel between subnets, NAT Gateways, and Transit Gateways.
* **How it works:** **CIDR (`x.x.x.x/prefix`)** reserves `prefix` bits for the network and `32 - prefix` bits for host IPs (e.g., `/16` = 65,536 IPs; `/20` = 4,096 IPs; `/24` = 256 IPs); **Route Tables** use **Longest Prefix Match** to pick the next hop (`local`, `igw`, `nat`, `tgw`, `vpce`).
* **Real-world production use:** Designing non-overlapping VPC CIDRs across `dev` (`10.10.0.0/16`), `staging` (`10.20.0.0/16`), and `prod` (`10.30.0.0/16`) so Transit Gateway / VPN peering works, and sizing EKS/GKE subnets so clusters never run out of Pod IPs!
* **Cost:** **`$0.00` (Core Networking Knowledge)**; poor CIDR planning causes massive painful migrations (rebuilding entire VPCs/EKS clusters!) when IPs run out or overlap.

---

## 1. Cheat Sheet Every DevOps Engineer Memorizes
| CIDR | Total IPs | AWS Usable IPs *(5 reserved)* | Typical Use |
| :--- | :--- | :--- | :--- |
| `/16` | 65,536 | 65,531 | Entire VPC (`10.0.0.0/16`) |
| `/20` | 4,096 | 4,091 | EKS Private App Subnet |
| `/24` | 256 | 251 | Public / DB / LB Subnet |
| `/28` | 16 | 11 | Small Endpoint / Bastion |

*(Remember: AWS reserves **5 IPs** per subnet—first 4 + last 1; Azure also reserves **5 IPs**; GCP reserves **4 IPs**.)*

---

## 2. Production Pitfalls to Avoid
1. **Never use default `172.31.0.0/16` or `10.0.0.0/16` in EVERY environment!** If `dev`, `prod`, and on-prem all use `10.0.0.0/16`, you **cannot** connect them via Transit Gateway or VPN later!
2. **EKS VPC CNI IP Exhaustion:** Every Pod in standard AWS VPC CNI consumes a real subnet IP—sizing an EKS subnet too small (`/26` = 59 IPs) blocks HPA autoscaling!

---

## 3. What Is the Cost?
* **Planning non-overlapping CIDRs upfront:** **`$0.00`** (saves weeks of cluster/VPC migration later).
