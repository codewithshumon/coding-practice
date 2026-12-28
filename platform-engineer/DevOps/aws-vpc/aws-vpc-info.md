# AWS VPC (Subnets, IGW, NAT, Flow Logs & Endpoints)

## Short Summary (TL;DR)
* **What it is:** AWS's software-defined isolated virtual network hosting your EC2s, ALBs, RDS, ElastiCache, Lambda ENIs, and EKS clusters inside a chosen region.
* **How it works:** Carves a `/16` CIDR into **public, private, and isolated DB subnets** across 2–3 Availability Zones, connecting via **Route Tables**, **Internet Gateway (IGW)**, **NAT Gateway**, and **VPC Endpoints**.
* **Real-world production use:** Standard production 3-tier isolation—ALBs public, apps/EKS private, databases completely isolated with zero internet route—audited via **VPC Flow Logs**.
* **Cost:** **VPC, Subnets, Route Tables, IGW, and Gateway Endpoints (S3/DynamoDB) are `$0.00` (Free)**; NAT Gateway ~$33/mo/AZ + GB processed.

---

## 1. AWS VPC Architecture
Keep public surface minimal: *only* ALBs/NLBs/NAT Gateways belong in public subnets; everything else stays in private subnets.

---

## 2. How Does It Work?
1. **Multi-AZ Design:** Build subnets across 2–3 AZs (`us-east-1a/b/c`) with one private route table per AZ pointing to that AZ's NAT Gateway.
2. **Endpoints (PrivateLink):**
   * **Gateway Endpoints (FREE):** S3 & DynamoDB.
   * **Interface Endpoints (~$7.30/mo/AZ):** ECR, Secrets Manager, SSM, CloudWatch Logs (eliminates NAT for fully air-gapped private workloads!).
3. **Connectivity:** **VPC Peering** (point-to-point) vs **Transit Gateway** (hub-and-spoke across dozens of VPCs/accounts).

---

## 3. How It Is Used in Real-World Production Apps
* **Debugging Drops:** Enable **VPC Flow Logs** to S3/CloudWatch to inspect `ACCEPT`/`REJECT` flows and use **Reachability Analyzer** to prove route + SG + NACL paths.

---

## 4. What Is the Cost?
* **VPC core + S3/DynamoDB Gateway Endpoints:** **`$0.00`**.
* **NAT Gateway:** ~$32.85/mo/AZ + `$0.045/GB`.
