# Azure Virtual Network (VNet)

## Short Summary (TL;DR)
* **What it is:** Your logically isolated private network in Azure (the Azure equivalent of **AWS VPC**)—manages IP ranges (CIDR), subnets, **Network Security Groups (NSGs)**, **Private Endpoints**, and VNet Peering.
* **How it works:** You carve a VNet (e.g., `10.10.0.0/16`) into subnets for AKS, Application Gateway, Private Endpoints, and Databases; **NSGs** filter traffic per subnet/NIC, and **Azure Private Link / Private Endpoints** give PaaS services (Postgres, Key Vault, Blob, ACR) private VNet IPs!
* **Real-world production use:** Hub-and-Spoke topology where a central `Hub VNet` (Azure Firewall, Bastion, VPN/ExpressRoute) connects via VNet Peering to `dev`, `staging`, and `prod` `Spoke VNets`.
* **Cost:** **VNets, Subnets, and NSGs are `$0.00` (free!)**; you pay for **VNet Peering (`$0.01/GB`)**, **Private Endpoints (`~$7.30/mo` each + `$0.01/GB`)**, and **NAT Gateway (`~$32/mo`)**.

---

## 1. What Is an Azure VNet?
**Azure Virtual Network (VNet)** is the foundational network layer for AKS, VMs, Application Gateway, and Private Endpoints. Unlike AWS VPC (where subnets are pinned to 1 AZ), **an Azure Subnet spans all Availability Zones in a region automatically**!

---

## 2. How Does It Work?
1. **NSGs (Network Security Groups):** Stateful L4 firewall rules attached to subnets (unlike AWS Security Groups, NSGs also support explicit `Deny` rules and **Service Tags** like `Internet` or `AzureLoadBalancer`).
2. **Private Endpoints (Private Link):** Assigns a private `10.10.x.x` IP inside your VNet to PaaS services (Key Vault, Blob Storage, ACR, Postgres) so you can disable public internet access on them completely.
3. **UDRs (User Defined Routes):** Route tables forcing outbound traffic through Azure Firewall or NAT Gateway.

---

## 3. How It Is Used in Real-World Production Apps
* **Hub-and-Spoke Enterprise Network:** Central `Hub VNet` holds Azure Firewall + Bastion; `Prod Spoke VNet` holds AKS + Postgres + Private Endpoints.
* **Production Best Practices:** Always use **Private Endpoints + Private DNS Zones** for Key Vault, ACR, Postgres, and Blob Storage in production.

---

## 4. What Is the Cost?
* **VNet, Subnets, NSGs, Route Tables:** **`$0.00` (Free)**.
* **VNet Peering (same region):** `$0.01/GB` inbound + `$0.01/GB` outbound.
* **Private Endpoint:** `~$0.01/hr` (**`~$7.30/month`**) + `$0.01/GB` processed.
