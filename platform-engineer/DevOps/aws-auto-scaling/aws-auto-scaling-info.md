# AWS Auto Scaling (EC2 ASG, Launch Templates & Target Tracking)

## Short Summary (TL;DR)
* **What it is:** AWS's elasticity service that automatically **launches, replaces unhealthy, and terminates EC2 instances** inside an **Auto Scaling Group (ASG)** to match demand and maintain high availability.
* **How it works:** Uses a versioned **Launch Template** (AMI, instance type, SG, IAM profile, user data) + **scaling policies** (**target tracking** e.g. keep CPU at 60%, scheduled, or step scaling) across multiple AZs.
* **Real-world production use:** Self-healing web/API fleets, zero-downtime **Instance Refresh** AMI rollouts, mixed On-Demand + Spot capacity, and backing EKS Managed Node Groups.
* **Cost:** **Auto Scaling itself is `$0.00` (Free)** — pay only for the EC2 instances running!

---

## 1. Why ASG Matters Even for `min=1, max=1`
Even a single-server app benefits from an ASG (`min=1, desired=1, max=1`): if the EC2 host suffers a hardware crash, AWS **automatically launches a replacement** and attaches it to your ALB!

---

## 2. How Does It Work?
1. **Health Check Type:** Always switch ASG health check from `EC2` to **`ELB`** when behind an ALB so hung apps (not just dead VMs) get replaced automatically.
2. **Instance Refresh:** Roll out new Packer AMIs cleanly with `minHealthyPercentage: 100` (creates healthy replacement before draining old node).
3. **Cooldown & Warmup:** Configure `instanceWarmup` so ASG waits for app boot before evaluating CPU scaling metrics again.

---

## 3. How It Is Used in Real-World Production Apps
* **Mixed Instances Policy:** Run 1–2 baseline On-Demand instances for guaranteed stability and burst with cheaper Spot instances across diverse families (`m7g`, `m6g`, `c7g`).

---

## 4. What Is the Cost?
* **ASG service:** **`$0.00` (Free)**; pay EC2 runtime only.
