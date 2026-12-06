# AWS EC2 (Elastic Compute Cloud)

## Short Summary (TL;DR)
* **What it is:** Virtual servers (VMs) in AWS on which you can run Linux or Windows workloads with full OS-level control.
* **How it works:** You pick an AMI (OS image), instance type (CPU/RAM), VPC subnet, Security Group (firewall), and EBS storage volume; AWS provisions the VM on Nitro hypervisors in seconds.
* **Real-world production use:** Runs Kubernetes worker nodes (EKS), self-hosted CI runners, bastion/jump hosts, legacy monoliths, and Auto Scaling web/worker fleets behind an Application Load Balancer (ALB).
* **Cost:** Billed per second/hour based on instance type, EBS disk, and outbound data transfer; **On-Demand** is highest, while **Savings Plans / Reserved Instances** save up to ~72% and **Spot Instances** save up to ~90%.

---

## 1. What Is EC2?
**Amazon Elastic Compute Cloud (EC2)** provides resizable virtual machines ("instances") in the cloud. Instead of buying physical servers, you rent virtual CPU, memory, storage, and networking on demand and scale up or down in minutes.

Key building blocks:
* **AMI (Amazon Machine Image):** The OS + pre-installed software template (Ubuntu, Amazon Linux 2023, Debian).
* **Instance Type:** Hardware profile—e.g., `t3.micro` (burstable), `m6i.large` (general purpose), `c6i.xlarge` (compute-optimized), `r6i.large` (memory-optimized), `g5.xlarge` (GPU).
* **EBS (Elastic Block Store):** Persistent network-attached SSD disks (`gp3`, `io2`) that survive instance stops/restarts.
* **Security Group:** Stateful virtual firewall controlling inbound/outbound ports (e.g., allow `443` from ALB, block `22` from `0.0.0.0/0`).

---

## 2. How Does It Work?
1. **Provisioning:** You launch an instance via AWS Console, Terraform, or CLI inside a **VPC** (usually a **private subnet** in production).
2. **Hypervisor (AWS Nitro):** AWS runs your VM on bare-metal servers using the lightweight Nitro system, giving near-bare-metal CPU, network (ENI), and disk (NVMe/EBS) performance.
3. **Identity & Access:** Instead of storing AWS access keys on disk, you attach an **IAM Instance Profile (Role)** so apps on EC2 get temporary credentials automatically via IMDSv2.
4. **Scaling & Health:** In production, EC2 instances sit inside an **Auto Scaling Group (ASG)** across multiple Availability Zones (AZs). If an instance crashes or CPU spikes, the ASG replaces or adds instances behind an **Application Load Balancer (ALB)**.

---

## 3. How It Is Used in Real-World Production Apps
* **Kubernetes Worker Nodes (EKS):** Managed node groups or Karpenter provision EC2 instances (`m6i.large`, `c6i.xlarge`) to run Docker/containerd Pods.
* **Auto Scaling Web/API Fleets:** An ALB distributes HTTPS traffic across EC2 instances in 2–3 AZs inside private subnets.
* **Self-Hosted CI/CD Runners & Build Agents:** Private GitHub Actions runners or Jenkins agents inside a VPC pushing to private ECR.
* **Legacy / Stateful Apps:** Monoliths or custom software that cannot be containerized easily yet.
* **Production Best Practices:**
  * Never expose SSH (`22`) to `0.0.0.0/0`—use **AWS Systems Manager (SSM) Session Manager** instead.
  * Enforce **IMDSv2** (`HttpTokens: required`) to prevent SSRF credential theft.
  * Use immutable AMIs (built with Packer) rather than SSHing in to manually patch servers.

---

## 4. What Is the Cost?
EC2 cost has **4 main parts**:
1. **Compute (Instance Hours/Seconds):**
   * **On-Demand:** Pay-as-you-go, no commitment (e.g., `t3.micro` ≈ `~$7.50/mo`, `t3.medium` ≈ `~$30/mo`, `m6i.large` ≈ `~$70/mo` in `us-east-1`).
   * **Compute Savings Plans / Reserved Instances (1-year or 3-year):** Save **~30%–72%** for steady-state baseline workloads.
   * **Spot Instances:** Up to **~70%–90% cheaper** using spare AWS capacity (AWS can reclaim with a 2-minute warning—great for stateless K8s workers, batch jobs, CI runners).
2. **EBS Storage:** `gp3` SSD is `~$0.08/GB-month` (e.g., 50 GB = `~$4/mo`) + snapshots (`~$0.05/GB-month`).
3. **Public IPv4 Address:** `$0.005/hour` (`~$3.60/mo` per public IPv4—even if attached to a stopped instance!).
4. **Data Transfer (Egress):** Inbound traffic is free; outbound internet egress costs `~$0.09/GB` (after first 100 GB/month free), and cross-AZ traffic costs `$0.01/GB` each way.

**Free Tier:** 750 hours/month of `t2.micro` or `t3.micro` (depending on region) for the first 12 months of a new AWS account.
