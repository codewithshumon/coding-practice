# AWS Transit Gateway (TGW)

## Short Summary (TL;DR)
* **What it is:** AWS's managed regional **network hub router** that interconnects up to thousands of **VPCs**, **AWS Direct Connect** links, and **Site-to-Site VPNs** across multiple AWS accounts in a **Hub-and-Spoke** topology.
* **How it works:** Acts as a Layer-3 cloud router; instead of creating N×N VPC Peering connections between `shared`, `dev`, `staging`, and `prod` VPCs, each VPC attaches once to the Transit Gateway, using **TGW Route Tables** to enforce isolation (`dev` cannot route to `prod`, while both can reach `shared`!).
* **Real-world production use:** Enterprise multi-account AWS Organizations networks where central Jenkins/Argo CD/Vault (`Shared-Services`) and a centralized **Inspection/Egress Firewall VPC** connect cleanly to dozens of workload VPCs.
* **Cost:** **`$0.05/hour` (`~$36.50/month`) per VPC/VPN attachment** + **`$0.02/GB`** of data processed across the Transit Gateway.

---

## 1. Transit Gateway vs. VPC Peering
* **VPC Peering (`$0/hr`, `$0.01/GB` cross-AZ):** Best for 2–3 VPCs (no transitive routing!).
* **Transit Gateway (`$36.50/mo/VPC`, `$0.02/GB`):** Mandatory once you have 4+ VPCs, on-prem VPN/Direct Connect, or centralized firewall inspection.

---

## 2. How Does It Work?
1. Share 1 Transit Gateway across AWS accounts via **AWS Resource Access Manager (RAM)**.
2. Create isolated **TGW Route Tables** (`prod-rt`, `nonprod-rt`, `inspection-rt`) so `dev` and `prod` stay strictly segmented.

---

## 3. What Is the Cost?
* **Per Attachment:** `$0.05/hour` (**`~$36.50/month`** per attached VPC or VPN).
* **Data Processing:** **`$0.02/GB`** sent across the Transit Gateway.
