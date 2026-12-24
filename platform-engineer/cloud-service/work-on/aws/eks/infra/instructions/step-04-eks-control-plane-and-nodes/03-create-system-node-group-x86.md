# Step 4 — Mini-Step 4.3: Create `system-ng-x86` Managed Node Group (`c7i-flex.large`)

**Folder:** `instructions/step-04-eks-control-plane-and-nodes/`  
**Target File:** `../../eks-cluster.tf`  
**Cost:** `2 × c7i-flex.large` (On-Demand, `~$0.08/hr` each — minus AWS Free Plan credits!)  
**Previous:** [`02-install-managed-addons-and-pod-identity.md`](./02-install-managed-addons-and-pod-identity.md)  
**Next:** [`../step-05-storage-and-managed-data/01-create-s3-media-bucket-and-data-sg.md`](../step-05-storage-and-managed-data/01-create-s3-media-bucket-and-data-sg.md)

---

## 1. What You Need to Do

Define `aws_eks_node_group.system`:
* `node_group_name = "system-ng-x86"`
* `ami_type = "AL2023_x86_64_STANDARD"` (**not** ARM `t4g.medium`, which is blocked on AWS Free Plan!)
* `instance_types = var.system_node_instance_types` (`["c7i-flex.large"]`)
* `capacity_type = "ON_DEMAND"`, `disk_size = 30`
* `subnet_ids` = **3 `private_app` subnets only** (never public or data subnets!)
* `scaling_config { desired_size = 2, min_size = 1, max_size = 3 }`
* `lifecycle { ignore_changes = [scaling_config[0].desired_size] }` (so autoscaling never fights `terraform plan`!)

---

## 2. Why We Are Doing It

* **Dedicated system pool:** Core controllers (`coredns`, `karpenter`, `aws-load-balancer-controller`, `external-secrets`, `jenkins`) run safely on predictable On-Demand nodes, while bursty app workloads can scale dynamically via Karpenter.

---

## 3. What Will Happen After Doing It

* Two healthy `AL2023` worker nodes join `voiceseek-eks-prod` across AZs, ready for Helm add-ons in Step 6.
