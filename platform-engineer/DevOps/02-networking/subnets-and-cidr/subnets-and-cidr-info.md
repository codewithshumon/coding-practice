# Subnets & CIDR Notation (IP Planning & VPC Design)

## Short Summary (TL;DR)
* **What it is:** **Classless Inter-Domain Routing (CIDR)** divides a larger IP block into smaller, isolated **subnets** for public apps, private workloads, databases, and Kubernetes pods.
* **How it works:** A prefix length `/N` fixes the first `N` network bits and leaves `32 - N` host bits (`2^(32-N)` total IPs). Example: `/24` = 256 IPs (254 usable on standard LANs, **251 usable in AWS VPCs** which reserve 5 IPs per subnet).
* **Real-world production use:** Splitting a `/16` VPC (65,536 IPs) into `/20` or `/24` public/private/DB subnets across 3 Availability Zones without exhausting IPs under EKS pod autoscaling.
* **Cost:** **`$0.00` (Free — design standard)**.

---

## 1. What Are Subnets & CIDR?
Subnetting groups hosts logically to enforce security boundaries (public vs private route tables) and contain broadcast domains.

---

## 2. How Does It Work?
1. **Quick Prefix Table (IPv4):**
   * `/16` = 65,536 IPs (typical VPC)
   * `/20` = 4,096 IPs (large EKS/private subnet)
   * `/24` = 256 IPs (standard subnet)
   * `/28` = 16 IPs (small link/firewall subnet)
   * `/32` = 1 single host IP (used in SG rules)
2. **AWS Reserved 5 IPs:** Network (`.0`), VPC router (`.1`), DNS (`.2`), future use (`.3`), broadcast (`.255`).
3. **Largest-Prefix-Match:** Routers always prefer the most specific matching CIDR route (e.g., `/24` beats `0.0.0.0/0`).

---

## 3. How It Is Used in Real-World Production Apps
* **EKS Pod IP Exhaustion Fix:** Give EKS worker subnets generous `/20` blocks or add secondary CGNAT `100.64.0.0/16` CIDRs + VPC CNI prefix delegation.

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
