# AWS Cloud Fundamentals (Core Services & Well-Architected)

## Short Summary (TL;DR)
* **What it is:** The core **Amazon Web Services (AWS)** building blocks used to run scalable, secure, and cost-effective cloud workloads across global **Regions and Availability Zones (AZs)**.
* **How it works:** Combines identity (**IAM**), networking (**VPC**, **Security Groups**, **Route 53**, **CloudFront**, **Load Balancers**), compute (**EC2**, **Auto Scaling**, **Lambda**, **ECS/EKS**), storage/data (**S3**, **RDS**, **DynamoDB**), messaging (**SQS/SNS**), security (**Secrets Manager**), observability (**CloudWatch**), **backups**, and **cost management** following the **Well-Architected Framework**.
* **Real-world production use:** Running multi-AZ web apps behind ALB + CloudFront + Route 53 with ECS/EKS or EC2 Auto Scaling, RDS Multi-AZ, S3 storage, Secrets Manager, and CloudWatch alarms.
* **Cost:** Pay-as-you-go per service; **AWS Free Tier** covers limited starter usage for 12 months / always-free quotas (always set **AWS Budgets** alerts!).

---

## 1. What Are AWS Cloud Fundamentals?
Knowing how core AWS services fit together lets you design highly available architectures, debug IAM/network issues, and control cloud spend without over-engineering.

---

## 2. How Does It Work?
1. **Identity & Security:** **IAM** (least-privilege policies, roles, OIDC), **Security Groups** (stateful instance firewalls), **Secrets Manager** (encrypted secret storage & rotation).
2. **Global & Networking:** **Regions & AZs** (multi-AZ HA), **VPC** (subnets, route tables, IGW/NAT), **Load Balancers** (ALB/NLB), **Route 53** (DNS & health checks), **CloudFront** (CDN).
3. **Compute & Scaling:** **EC2** (VMs), **Auto Scaling Groups** (elastic EC2 capacity), **Lambda** (serverless functions), **ECS** (AWS container orchestrator), **EKS** (managed Kubernetes).
4. **Storage & Databases:** **S3** (durable object storage), **RDS** (managed relational SQL), **DynamoDB** (serverless NoSQL).
5. **Messaging, Ops & Governance:** **SQS** (queues) & **SNS** (pub/sub notifications), **CloudWatch** (logs, metrics, alarms), **Backups** (snapshots/AWS Backup), **Cost Management** (Budgets, Cost Explorer, tagging), and the **6 Well-Architected Pillars** (Operational Excellence, Security, Reliability, Performance Efficiency, Cost Optimization, Sustainability).

---

## 3. How It Is Used in Real-World Production Apps
* **Standard 3-Tier HA Pattern:** Route 53 → CloudFront → ALB → ECS/EKS/EC2 ASG (private subnets) → RDS/DynamoDB + SQS/S3, monitored by CloudWatch and protected by IAM roles.

---

## 4. What Is the Cost?
* **Pricing Model:** Pay-as-you-go (compute hours, storage GB, data transfer out, managed DB hours).
* **Best Practice:** Always enable AWS Budgets + SNS billing alerts and use Savings Plans/Spot instances for predictable or fault-tolerant workloads.
