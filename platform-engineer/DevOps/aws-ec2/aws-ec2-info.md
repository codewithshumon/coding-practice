# AWS EC2 (Elastic Compute Cloud, Instance Families & IMDSv2)

## Short Summary (TL;DR)
* **What it is:** AWS's resizable virtual machines (**instances**) powering web servers, Kubernetes worker nodes, self-hosted DBs, build agents, and legacy workloads.
* **How it works:** Launches from immutable **AMIs** (golden images built with Packer) into VPC subnets with **EBS** volumes, **Security Groups**, and **IAM Instance Profiles**; supports **On-Demand, Savings Plans/Reserved, and Spot**.
* **Real-world production use:** Running **Graviton (`t4g`/`m7g`/`c7g` ARM64)** instances for 20–40% better price-performance, enforced **IMDSv2**, and **zero-SSH access via SSM Session Manager**.
* **Cost:** Pay per second/hour (`t4g.nano` ~$3/mo, `t3.micro` 750 hrs/mo free tier 12 mo; **Spot saves 60–90%**).

---

## 1. What Is EC2?
EC2 gives you full OS control on AWS infrastructure—used directly in Auto Scaling Groups or underneath managed services like EKS node groups.

---

## 2. How Does It Work?
1. **Instance Families:** `t` (burstable web/dev), `m` (general purpose), `c` (compute), `r` (memory/DBs), `i` (NVMe storage), `g`/`p` (GPUs). Suffix `g` = **Graviton ARM64** (cheaper & faster!).
2. **Purchasing Models:** On-Demand (flexible), Savings Plans (1/3-yr commit, up to 72% off), **Spot** (spare capacity up to 90% off — 2-min interruption warning!).
3. **Security Hardening:** Enforce **`IMDSv2`** (`http_tokens = "required"` blocks SSRF credential theft!), encrypted EBS `gp3`, and **SSM** instead of open SSH port 22.

---

## 3. How It Is Used in Real-World Production Apps
* **Golden AMI + ASG:** Bake apps/agents with Packer → deploy via Launch Templates + Auto Scaling Groups (never manually SSH-patch long-lived pets!).

---

## 4. What Is the Cost?
* **Per-second billing**; e.g., `t4g.small` ~$12/mo On-Demand (~$4/mo Spot).
