# VPC Basics (Cloud Virtual Networks, Subnets, IGW & Endpoints)

## Short Summary (TL;DR)
* **What it is:** A **Virtual Private Cloud (VPC)** is your logically isolated private network inside AWS, GCP, or Azure where compute, databases, and load balancers live.
* **How it works:** Defined by a primary **CIDR block** (e.g., `10.0.0.0/16`), carved into **public subnets** (route to **Internet Gateway**) and **private subnets** (no direct internet inbound; outbound via **NAT** or **VPC Endpoints**).
* **Real-world production use:** Standard multi-AZ isolation—ALBs in public subnets, app servers/EKS nodes in private subnets, RDS/Redis in isolated DB subnets with zero internet route.
* **Cost:** **VPCs, subnets, route tables, IGW, and Gateway Endpoints (S3/DynamoDB) are `$0.00` (Free)**; NAT Gateways and Interface Endpoints cost hourly.

---

## 1. What Is a VPC?
A VPC gives you software-defined control over cloud IP space, segmentation, routing, peering, and firewall boundaries just like your own data center network.

---

## 2. How Does It Work?
1. **3-Tier Subnet Layout (per AZ):**
   * **Public:** Load Balancers, NAT Gateways, Bastion (route `0.0.0.0/0` → IGW).
   * **Private App:** EC2 ASG, ECS, EKS nodes (route `0.0.0.0/0` → NAT Gateway).
   * **Isolated Data:** RDS, ElastiCache (no `0.0.0.0/0` internet route at all).
2. **Private Connectivity:** Connect VPCs via **VPC Peering** or **Transit Gateway**; access S3/ECR/Secrets Manager privately using **VPC Endpoints** (PrivateLink).
3. **DNS Settings:** Enable DNS resolution + DNS hostnames so private RDS/endpoint FQDNs work.

---

## 3. How It Is Used in Real-World Production Apps
* **Default VPC Hygiene:** Never deploy production workloads into the cloud provider's default all-public VPC—build a clean IaC VPC spanning 2–3 AZs.

---

## 4. What Is the Cost?
* **VPC / Subnets / IGW / Gateway Endpoints:** **`$0.00` (Free)**.
* **Interface Endpoints (PrivateLink):** `~$7.30/mo per AZ` + GB processed.
