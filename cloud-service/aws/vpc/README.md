# AWS VPC (Virtual Private Cloud)

## Short Summary (TL;DR)
* **What it is:** Your logically isolated virtual network inside AWS—controls IP ranges (CIDR), public vs. private subnets, Route Tables, Internet Gateways, NAT Gateways, Security Groups, and VPC Endpoints.
* **How it works:** You split a VPC CIDR (e.g., `10.0.0.0/16`) across 2–3 Availability Zones into **public subnets** (ALB, NAT Gateway) and **private subnets** (EKS nodes, EC2, RDS), routing outbound internet traffic from private subnets through a NAT Gateway or **VPC Endpoints**.
* **Real-world production use:** Every production EKS, EC2, and RDS workload lives inside a VPC—public subnets hold only Load Balancers, while apps and databases stay unreachable from the public internet inside private subnets.
* **Cost:** The VPC, subnets, route tables, and Internet Gateway are **`$0` (free)**; **NAT Gateways (`~$32/mo` each + `$0.045/GB`)** and **Interface VPC Endpoints (`~$7.30/mo` per AZ)** are the main costs.

---

## 1. What Is a VPC?
**Amazon Virtual Private Cloud (VPC)** is your private data-center network inside AWS. Nothing (EC2, EKS, RDS, ALB, Lambda-in-VPC) can launch without a VPC.

Key components:
* **Subnets:** Public (has a route to an **Internet Gateway / IGW**) vs. Private (no direct IGW route).
* **NAT Gateway:** Lets private-subnet instances/Pods make outbound internet requests (pull images, call Stripe API) without allowing inbound internet connections.
* **Security Groups (SG):** Stateful firewalls attached to ENIs/instances/Pods (allow only needed ports, e.g., ALB $\rightarrow$ EKS, EKS $\rightarrow$ RDS).
* **Network ACLs (NACL):** Stateless subnet-level firewalls (optional extra layer).
* **VPC Endpoints (Gateway & Interface):** Private connections to S3, DynamoDB, ECR, Secrets Manager, and CloudWatch without traversing the public internet or paying NAT Gateway per-GB fees.

---

## 2. How Does It Work?
1. **Traffic In (Ingress):** Internet user $\rightarrow$ **IGW** $\rightarrow$ **ALB** (in Public Subnet) $\rightarrow$ **EKS Pod / EC2** (in Private Subnet) $\rightarrow$ **RDS** (in Isolated DB Subnet).
2. **Traffic Out (Egress):** EKS Pod in Private Subnet $\rightarrow$ Route Table sends `0.0.0.0/0` to **NAT Gateway** (in Public Subnet) $\rightarrow$ **IGW** $\rightarrow$ Internet.
3. **Private AWS Access:** Route Table sends S3 traffic directly to an **S3 Gateway Endpoint** (`$0/GB` instead of `$0.045/GB` via NAT!).

---

## 3. How It Is Used in Real-World Production Apps
* **3-Tier Multi-AZ Architecture:** 3 Availability Zones × (Public Subnet + Private App Subnet + Isolated DB Subnet).
* **Hub-and-Spoke (Transit Gateway / VPC Peering):** Connects `shared-services` VPC (Jenkins/Argo CD) to `dev`, `staging`, and `prod` VPCs.
* **Production Best Practices:**
  * Put **only** ALBs, NLBs, and NAT Gateways in public subnets—never databases or EKS worker nodes.
  * Always create **S3 & DynamoDB Gateway Endpoints** (they are **100% free** and cut NAT Gateway bills dramatically).
  * Enable **VPC Flow Logs** (sent to S3/CloudWatch) for security auditing and debugging dropped packets.

---

## 4. What Is the Cost?
* **VPC, Subnets, Route Tables, IGW, Security Groups, S3/DynamoDB Gateway Endpoints:** **`$0.00` (Free)**.
* **NAT Gateway:** **`$0.045/hour` (`~$32.40/month` per AZ)** + **`$0.045/GB`** processed (3 AZs = `~$97/mo` before data!).
* **Interface VPC Endpoints (ECR, Secrets Manager, KMS, etc.):** **`$0.01/hour` (`~$7.30/month` per AZ)** + `$0.01/GB`.
* **Cross-AZ Data Transfer:** `$0.01/GB` each way when traffic crosses AZ boundaries.
