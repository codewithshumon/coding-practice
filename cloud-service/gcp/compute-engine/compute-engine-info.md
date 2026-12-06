# Google Compute Engine (GCE)

## Short Summary (TL;DR)
* **What it is:** GCP's Linux/Windows virtual machines (the GCP equivalent of **AWS EC2** / **Azure VMs**) running on Google's global infrastructure with **live migration** during host maintenance.
* **How it works:** You pick a machine family (`e2`, `n2`, `c3`, `g2` GPU), Persistent Disk (`pd-balanced`, `pd-ssd`, `Hyperdisk`), VPC subnet, and **Service Account**; **Managed Instance Groups (MIGs)** handle multi-zone auto-scaling and auto-healing.
* **Real-world production use:** Powers GKE Standard worker nodes, self-hosted GitHub Actions/Jenkins runners, bastion hosts (accessed via **IAP Tunneling** with zero public IPs!), and custom stateful workloads.
* **Cost:** Billed per second (1-min min); **Sustained Use Discounts** apply automatically (up to ~30% off), **Committed Use Discounts (CUDs)** save up to **~57%–70%**, and **Spot VMs** save **~60%–91%**.

---

## 1. What Is Compute Engine?
**Google Compute Engine (GCE)** provides customizable VMs with unique features like **Custom Machine Types** (pick exact vCPU + RAM, e.g., 3 vCPU + 7 GB RAM) and **Live Migration** (Google moves running VMs across physical hosts during maintenance with zero reboot!).

---

## 2. How Does It Work?
1. **Identity-Aware Proxy (IAP) for SSH:** Instead of opening port `22` to the internet, engineers SSH to private VMs through Google's **IAP Tunnel** (`gcloud compute ssh --tunnel-through-iap`).
2. **MIGs (Managed Instance Groups):** Regional MIGs spread VMs across 3 zones and auto-scale/auto-heal behind Cloud Load Balancing.

---

## 3. How It Is Used in Real-World Production Apps
* **GKE Worker Nodes & Bastion-Free Ops:** GKE Standard nodes are GCE MIGs under the hood; Spot VMs cut CI/batch/stateless compute bills by 70–90%.

---

## 4. What Is the Cost?
* **Always-Free Tier:** 1 `e2-micro` VM/month (`us-west1`/`us-central1`/`us-east1`) + 30 GB standard disk.
* **On-Demand:** `e2-micro` (`~$6.10/mo`), `e2-medium` (`~$24.50/mo`), `n2-standard-2` (`~$71/mo`).
* **Committed Use Discounts (1-yr / 3-yr):** Save **~37%–70%**.
* **Spot VMs:** **60%–91% cheaper** (preemptible with 30s notice).
* **Persistent Disk (`pd-balanced`):** `~$0.10/GB-month`.
