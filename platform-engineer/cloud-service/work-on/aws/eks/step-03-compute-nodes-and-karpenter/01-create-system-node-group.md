# EKS Step 3 — Mini-Step 3.1: Create System Managed Node Group (Graviton `t4g.medium`)

**Folder:** `eks/step-03-compute-nodes-and-karpenter/`  
**Cost:** `~$0.0336/hr` per `t4g.medium` node (`2` nodes = `~$0.067/hr`; lab can start with `1`–`2` nodes!)  
**Where to Go:** **EKS → `voiceseek-eks-prod` → Compute → Add node group**  
**Previous:** [`../step-02-eks-control-plane-and-addons/04-install-managed-eks-addons.md`](../step-02-eks-control-plane-and-addons/04-install-managed-eks-addons.md)  
**Next:** [`02-install-karpenter-controller.md`](./02-install-karpenter-controller.md)

---

## 1. Quick Reference Table

| # | Field Name | Value to Put | Why |
|---|---|---|---|
| 1 | **Node group name** | **`system-ng`** | Dedicated for cluster controllers (`CoreDNS`, `Karpenter`, `AWS LBC`, `ESO`, `Jenkins`) |
| 2 | **Node IAM role** | `voiceseek-eks-node-role` (`AmazonEKSWorkerNodePolicy`, `AmazonEKS_CNI_Policy`, `AmazonEC2ContainerRegistryReadOnly`, `AmazonSSMManagedInstanceCore`) | Zero SSH debugging + pulls from ECR |
| 3 | **AMI type** | **`AL2023_ARM_64_STANDARD`** *(Amazon Linux 2023 ARM64)* | Cheaper Graviton compute + modern containerd |
| 4 | **Capacity type** | **`On-Demand`** | System add-ons & Jenkins controller should NOT run on Spot! |
| 5 | **Instance type** | **`t4g.medium`** (`2` vCPU, `4` GiB RAM) | Enough memory for system controllers + Jenkins (too small on `t4g.small`!) |
| 6 | **Scaling config** | Lab: `min=1, desired=2, max=3` *(Prod: `min=2, desired=2, max=4`)* | Spans AZs for HA |
| 7 | **Subnets** | **3 Private App Subnets (`2a`, `2b`, `2c`)** | Zero public IPs on worker nodes |
| 8 | **Kubernetes taint** | *(Optional when Karpenter is active)* `CriticalAddonsOnly=true:NoSchedule` | Keeps app Pods on Karpenter Spot nodes |

---

## 2. Verification & Next Step
```bash
kubectl get nodes -o wide
kubectl get pods -A
```
Confirm nodes are **`Ready`** and `coredns` + `ebs-csi-controller` are **`Running`**, then move to **[`02-install-karpenter-controller.md`](./02-install-karpenter-controller.md)**.
