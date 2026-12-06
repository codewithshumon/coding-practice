# Azure AKS (Azure Kubernetes Service)

## Short Summary (TL;DR)
* **What it is:** Azure's managed Kubernetes service (Azure equivalent of AWS EKS)—Microsoft manages and patches the Kubernetes control plane (`kube-apiserver`, `etcd`, `kube-scheduler`, `kube-controller-manager`) for you.
* **How it works:** You deploy worker **Node Pools** (System + User VM Scale Sets or Spot pools) inside an Azure VNet, integrated with **Microsoft Entra ID** (Workload Identity), **Azure Key Vault**, **ACR**, and **Application Gateway / NGINX Ingress**.
* **Real-world production use:** Enterprise platform for running containerized microservices (Node, Python, Go), GitOps with Argo CD, Helm charts, HPA/KEDA autoscaling, and Prometheus/Grafana observability.
* **Cost:** **Free Tier control plane is `$0.00/month`**; **Standard Tier (99.95% Uptime SLA)** is **`$0.10/hour` (`~$73/month`) per cluster**—plus worker VMs, Managed Disks, Load Balancer/NAT Gateway, and egress.

---

## 1. What Is AKS?
**Azure Kubernetes Service (AKS)** is CNCF-conformant managed Kubernetes on Azure. Microsoft handles control plane availability, etcd snapshots, and control-plane upgrades while you manage your Pod workloads and worker node pools.

---

## 2. How Does It Work?
1. **Control Plane:** Managed by Azure (`Free` tier for dev/test; `Standard` tier for production with 99.95% SLA across Availability Zones).
2. **Node Pools (VMSS):**
   * **System Node Pool:** Runs `coredns`, `metrics-server`, and kube-system pods.
   * **User Node Pools:** Run your app Pods (can mix standard VMs and **Azure Spot** VMs, plus **Node Autoprovisioning / Karpenter**).
3. **Azure Integrations:**
   * **Azure CNI Overlay:** Scales to thousands of Pods without exhausting VNet IPs.
   * **Workload Identity:** Lets Pods authenticate to Key Vault or Blob Storage using Entra ID—zero static secrets.

---

## 3. How It Is Used in Real-World Production Apps
* **Multi-AZ Microservices + GitOps:** Argo CD runs in AKS syncing Helm charts from GitHub/Azure Repos; NGINX or Application Gateway for Containers handles HTTPS Ingress.
* **Production Best Practices:**
  * Use **Private AKS Cluster** (or API Server Authorized IP Ranges) in production.
  * Separate **System** and **User** node pools with taints so app spikes never crash `coredns`.
  * Enable **Workload Identity** + **Key Vault CSI Driver** (never store secrets in Git).

---

## 4. What Is the Cost?
* **Control Plane:** Free Tier = **`$0/mo`** (no financial SLA); Standard Tier = **`$0.10/hr` (`~$73/mo`)** (recommended for prod).
* **Worker Nodes (VM Scale Sets):** Same as Azure VM pricing (e.g., 3 × `Standard_D2s_v5` ≈ `~$210/mo`, or up to ~70–90% off with Spot/Savings Plans).
* **Networking & Storage:** Azure Standard Load Balancer (`~$18/mo` + rules), Managed OS Disks (`~$4–$10/mo` per node), NAT Gateway (`~$32/mo`).
