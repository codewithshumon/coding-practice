# Azure Virtual Machines (VMs)

## Short Summary (TL;DR)
* **What it is:** Azure's on-demand Linux/Windows virtual servers (the Azure equivalent of **AWS EC2**) giving full OS-level control.
* **How it works:** You choose a VM size (`Standard_B2s`, `Standard_D2s_v5`), OS image, VNet subnet, **Network Security Group (NSG)**, **Managed Disk** (Premium SSD), and **Managed Identity**; **VM Scale Sets (VMSS)** handle multi-AZ auto-scaling.
* **Real-world production use:** Runs AKS worker node pools, self-hosted Azure DevOps/GitHub runners, bastion/jump servers, and legacy Windows/.NET or stateful Linux apps.
* **Cost:** Billed per second/hour (`Standard_B1s` ≈ `~$7.50/mo`, `Standard_D2s_v5` ≈ `~$70/mo`) plus Managed Disk (`~$5–$10/mo`) and Public IP (`~$3.65/mo`); **Azure Savings Plans / Reserved VMs** save up to **~72%**, and **Spot VMs** save up to **~90%**.

---

## 1. What Are Azure Virtual Machines?
**Azure VMs** provide Infrastructure-as-a-Service (IaaS) compute. For high availability in production, VMs are deployed via **Virtual Machine Scale Sets (VMSS)** spread across **Availability Zones (1, 2, 3)**.

---

## 2. How Does It Work?
1. **Compute + Storage:** Each VM attaches an OS **Managed Disk** (`Standard SSD`, `Premium SSD v2`, or `Ultra Disk`) and optional data disks.
2. **Networking:** Connects via a **NIC** to a private VNet subnet, filtered by an **NSG** (firewall).
3. **Identity:** Attach a **System/User-Assigned Managed Identity** so apps on the VM authenticate to Key Vault/Blob Storage without passwords.

---

## 3. How It Is Used in Real-World Production Apps
* **AKS Node Pools & Self-Hosted CI Agents:** VMSS powers AKS worker nodes and private CI/CD runners.
* **Production Best Practices:**
  * Never assign Public IPs or open SSH (`22`)/RDP (`3389`) to `0.0.0.0/0`—use **Azure Bastion** or private VPN.
  * Use **Azure Hybrid Benefit** if you already own Windows Server/SQL licenses (saves up to 40%+).

---

## 4. What Is the Cost?
* **On-Demand:** `Standard_B1s` (`~$7.50/mo`), `Standard_B2s` (`~$30/mo`), `Standard_D2s_v5` (`~$70/mo`).
* **Savings Plans / 1-yr or 3-yr Reservations:** Save **~30%–72%**.
* **Azure Spot VMs:** Up to **~90% off** (evictable with 30s notice—ideal for batch/CI/stateless AKS pools).
* **Managed Disks & Public IP:** 64 GB Premium SSD ≈ `~$10/mo`; Static Public IPv4 ≈ `~$3.65/mo`.
