# EKS Step 3 — Mini-Step 3.1: Create System Managed Node Group (`system-ng`)

**Phase:** 1 (AWS Console + CLI) | **Folder:** `eks/step-03-compute-nodes-and-karpenter/`  
**Cost:** `~$0.0336/hr` per `t4g.medium` On-Demand node (`2` nodes = `~$0.067/hr`)  
**Where to Go:** **EKS → `voiceseek-eks-prod` → `Compute` tab → `Add node group`** (First create **`voiceseek-eks-node-role`** in IAM!)  
**Previous:** [`../step-02-eks-control-plane-and-addons/04-install-managed-eks-addons.md`](../step-02-eks-control-plane-and-addons/04-install-managed-eks-addons.md)  
**Next:** [`02-install-karpenter-controller.md`](./02-install-karpenter-controller.md)

---

## 1. Prerequisite IAM Role: `voiceseek-eks-node-role` (`IAM → Roles`)
* Trusted entity: **`AWS service → EC2`**
* Attach **4 AWS Managed Policies**:
  1. `AmazonEKSWorkerNodePolicy`
  2. `AmazonEKS_CNI_Policy`
  3. `AmazonEC2ContainerRegistryReadOnly`
  4. `AmazonSSMManagedInstanceCore` *(zero SSH port `22` debugging!)*

---

## 2. Quick Reference Table — Node Group (`Add node group`)

| # | Exact Console Field Name | Exact Value to Put | Cost Impact | Mutability |
|---|---|---|---|---|
| 1 | **Name** | **`system-ng`** | — | Immutable |
| 2 | **Node IAM role** | **`voiceseek-eks-node-role`** | `$0.00` | Immutable |
| 3 | **AMI type** | **`Amazon Linux 2023 (AL2023_ARM_64_STANDARD)`** | Lower Graviton cost | Update via AMI version |
| 4 | **Capacity type** | **`On-Demand`** | `~$0.0336/hr`/node | Immutable |
| 5 | **Instance types** | **`t4g.medium`** (`2` vCPU, `4` GiB RAM) — *Free Plan lab used **`c7i-flex.large`** (`AL2023_x86_64_STANDARD`, `system-ng-x86`)* | `~$0.0336/hr`/node | Immutable |
| 6 | **Disk size** | **`30 GiB`** (`gp3` encrypted if using Launch Template) | `~$0.08/GB-mo` | Mutable via LT |
| 7 | **Scaling configuration** | Lab: `Desired = 2`, `Min = 1`, `Max = 3` *(Prod: `2 / 2 / 4`)* | — | Mutable anytime |
| 8 | **Subnets** | **`3` Private App Subnets (`2a`, `2b`, `2c`)** | `$0.00` | Immutable |
| 9 | **Configure remote access (SSH)** | **Disabled (OFF)** *(use SSM Session Manager!)* | `$0.00` | Immutable |
| 10 | **Kubernetes taints** | *(Optional when Karpenter is active)* `CriticalAddonsOnly=true:NoSchedule` | `$0.00` | Mutable |

---

## 3. Field-by-Field Deep Explanation
* **Why `t4g.medium` (4 GiB) Instead of `t4g.small` (2 GiB)?** System controllers (`CoreDNS`, `Karpenter`, `AWS LBC`, `ESO`, `Jenkins Controller`, `Prometheus`) run ~12+ Pods — `t4g.small` runs out of RAM (`OOMKilled` / `Pending`!).
* **Why `On-Demand` for `system-ng`?** You never want **Jenkins Controller** or **Karpenter** itself evicted by a Spot interruption! App Pods run cheaply on **Karpenter Spot** nodes (`Step 3.3`).
* **IMDSv2 Hop Limit = `1` (Hardening):** Set via Launch Template so application Pods **cannot query EC2 instance metadata to steal `voiceseek-eks-node-role`**!

---

## 4. Verification & Immediate Next Step
```bash
kubectl get nodes -o wide
kubectl get pods -A
```
Confirm both `t4g.medium` nodes show **`Ready`** and `coredns` + `ebs-csi-controller` are **`Running`**, then go to **[`02-install-karpenter-controller.md`](./02-install-karpenter-controller.md)**.
