# EKS Step 2 — Mini-Step 2.4: Install & Verify Managed EKS Add-ons

**Folder:** `eks/step-02-eks-control-plane-and-addons/`  
**Cost:** **`$0.00`** (AWS Managed Add-on software is free; EBS volumes use standard `gp3` storage cost)  
**Where to Go:** **EKS → `voiceseek-eks-prod` → Add-ons**  
**Previous:** [`03-configure-access-entries-and-kubeconfig.md`](./03-configure-access-entries-and-kubeconfig.md)  
**Next:** [`../step-03-compute-nodes-and-karpenter/01-create-system-node-group.md`](../step-03-compute-nodes-and-karpenter/01-create-system-node-group.md)

---

## 1. Managed Add-ons Checklist

| # | Add-on Name | Key Configuration | Why Needed |
|---|---|---|---|
| 1 | **`vpc-cni`** (`Amazon VPC CNI`) | Enable **`ENABLE_PREFIX_DELEGATION = true`** (for max Pod density per node!) | Gives every Pod a real VPC IP |
| 2 | **`coredns`** | Default (becomes `Active` once System Node Group launches in Step 3!) | In-cluster DNS (`backend.voiceseek-prod.svc.cluster.local`) |
| 3 | **`kube-proxy`** | Default | Routes Kubernetes `ClusterIP` Services |
| 4 | **`eks-pod-identity-agent`** | Default | Enables modern **EKS Pod Identity** (zero node IAM creds!) |
| 5 | **`aws-ebs-csi-driver`** | Attach Pod Identity Role (`AmazonEBSCSIDriverPolicy`) | Lets **Jenkins PVC**, Prometheus, & Loki mount EBS `gp3` volumes! |
| 6 | **`metrics-server`** *(optional add-on or Helm)* | Default | Powers `kubectl top pods` and **HPA** autoscaling! |

---

## 2. Gotchas
* **`coredns` & `aws-ebs-csi-driver` show `Degraded` before Step 3:** Totally normal! Pods cannot schedule until the **System Node Group** (`Step 3.1`) launches EC2 worker nodes.
* **EBS `gp3` Default `StorageClass`:** In Step 3 we will ensure `gp3` (`encrypted: true`) is marked default so Jenkins PVC & Grafana automatically get KMS-encrypted `gp3` disks instead of old `gp2`!

---

## 3. Verification & Next Step
Confirm all 5–6 add-ons are listed under **Add-ons**, then launch worker nodes in **[`../step-03-compute-nodes-and-karpenter/01-create-system-node-group.md`](../step-03-compute-nodes-and-karpenter/01-create-system-node-group.md)**.
