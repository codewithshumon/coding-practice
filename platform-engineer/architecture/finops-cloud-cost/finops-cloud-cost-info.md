# FinOps & Cloud Cost Optimization

## Short Summary (TL;DR)
* **What it is:** Cloud financial accountability and engineering discipline (**FinOps**) that gives engineering teams real-time visibility into cloud spend and continuously eliminates waste without hurting reliability.
* **How it works:** Combines mandatory **Cost Allocation Tags/Labels** (`env`, `team`, `service`), **Kubernetes cost attribution (`OpenCost` / `Kubecost`)**, **Compute Optimization** (Graviton ARM64 + Karpenter Spot + Savings Plans), **Storage/Network Hygiene** (S3/ECR Lifecycle, VPC Endpoints vs NAT Gateway, CloudWatch log filtering), and automated **Non-Prod Schedules** (shutting down `dev`/`staging` nights & weekends).
* **Real-world production use:** Typical Senior/Staff DevOps engineers cut AWS/Azure/GCP bills by **35%–60%** within 60 days using these exact levers while keeping `prod` Multi-AZ HA intact.
* **Cost:** **OpenCost, Infracost (PR cost diffing!), and AWS Cost Explorer/Budgets are `$0.00` (Free)**; **Kubecost Enterprise / Vantage** are paid SaaS.

---

## 1. Top 6 Real-World Production Cost Levers
1. **Right-Sizing & Graviton (`arm64`):** AWS Graviton / GCP Tau / Azure Ampere VMs are **20%–40% cheaper and faster** for Node/Python/Go containers.
2. **Pricing Mix:** **Compute Savings Plans / CUDs** (1-yr/3-yr) for steady baseline (`~40–60%` off) + **Spot** via Karpenter for stateless/CI workloads (`~70–90%` off).
3. **NAT Gateway & Cross-AZ Egress:** Add free **S3/DynamoDB Gateway Endpoints** and keep chatty microservices/Redis in the same AZ when possible (`$0.01/GB` cross-AZ adds up fast!).
4. **CloudWatch / Log Analytics Hygiene:** Set 14–30 day log retention (never "Never Expire"!), drop `/health` HTTP 200 spam at ingestion (`$0.50–$2.76/GB`).
5. **Orphan Cleanup:** Delete unattached EBS volumes, idle Load Balancers (`$20/mo` each), old snapshots, and unused Elastic/Public IPv4s (`$3.60/mo` each!).
6. **Infracost in CI:** Run `infracost` on Terraform PRs so engineers see *"This PR adds +$340/month"* **before** merging!
