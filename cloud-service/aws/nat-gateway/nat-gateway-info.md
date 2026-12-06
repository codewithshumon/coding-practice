# AWS NAT Gateway (Network Address Translation)

## Short Summary (TL;DR)
* **What it is:** A managed AWS networking gateway inside a **public subnet** that allows resources in **private subnets** (EKS Pods, EC2, Lambda-in-VPC) to make **outbound** requests to the internet while blocking all unsolicited **inbound** internet connections.
* **How it works:** Private-subnet Route Tables send `0.0.0.0/0` traffic to the NAT Gateway; the NAT Gateway swaps private IPs (`10.0.x.x`) for its fixed **Elastic IP (EIP)** and forwards traffic through the Internet Gateway (IGW).
* **Real-world production use:** Lets private EKS worker nodes call third-party APIs (Stripe, SendGrid, GitHub) and gives external partners a **single static allowlisted IP** per AZ, while keeping Pods/DBs unreachable from the internet.
* **Cost:** **Often one of the biggest surprise AWS bills!** **`$0.045/hour` (`~$32.40/mo`) per NAT Gateway** + **`$0.045/GB`** processed (3 AZs = `~$97/mo` before data!). Always pair with **free S3/DynamoDB Gateway Endpoints** and **ECR Interface Endpoints** to avoid paying `$0.045/GB` for AWS-to-AWS traffic.

---

## 1. What Is a NAT Gateway?
**AWS NAT Gateway** (part of VPC networking) gives private-subnet workloads one-way outbound internet access without exposing them to inbound internet attacks. It replaces self-managed NAT EC2 instances with a managed, auto-scaling (up to 100 Gbps) AWS service.

---

## 2. How Does It Work?
1. **Placement:** Deployed in a **Public Subnet** with an attached **Elastic IP (EIP)**.
2. **Routing:** Each **Private Subnet** Route Table has `0.0.0.0/0 -> nat-xxxxxxxx`.
3. **High Availability (1 per AZ):** In production, you deploy **1 NAT Gateway in each Availability Zone** (e.g., 3 AZs = 3 NAT Gateways) so if AZ-a goes down, private subnets in AZ-b and AZ-c stay online and avoid `$0.01/GB` cross-AZ charges.
4. **Dev Cost Optimization:** In `dev`/`staging`, teams use **1 shared NAT Gateway** (`~$32/mo` instead of `~$97/mo`).

---

## 3. How It Is Used in Real-World Production Apps
* **Outbound Whitelisting:** Payment gateways or bank APIs require a static IP allowlist—all EKS egress routes through your NAT Gateways' Elastic IPs.
* **Zero-Exposure Private Nodes:** EKS worker nodes and EC2 instances have **no public IPv4 addresses**, yet can still install OS security patches or call external SaaS webhooks.
* **Production Best Practices:**
  * Always add **S3 & DynamoDB Gateway VPC Endpoints (`$0`)** so S3 backups/ECR image layers don't flow through NAT Gateway at `$0.045/GB`.
  * Monitor `BytesOutToDestination` in CloudWatch to catch runaway NAT data charges early.

---

## 4. What Is the Cost?
* **Hourly Charge:** `$0.045/hour` = **`~$32.40/month`** per NAT Gateway (`3 AZs` = `~$97.20/month`).
* **Data Processing:** **`$0.045/GB`** for every GB passing through it (in addition to standard `$0.09/GB` internet egress!).
* **Elastic IP:** Free while attached to the running NAT Gateway.
