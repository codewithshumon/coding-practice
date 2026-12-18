# EKS Step 2 — Mini-Step 2.4: Install & Configure Managed EKS Add-ons

**Phase:** 1 (AWS Console + CLI) | **Folder:** `eks/step-02-eks-control-plane-and-addons/`  
**Cost:** **`$0.00`** (AWS Managed Add-on software is free; EBS volumes use standard `gp3` storage)  
**Where to Go:** **EKS → `voiceseek-eks-prod` → `Add-ons` tab → `Get more add-ons`**  
**Previous:** [`03-configure-access-entries-and-kubeconfig.md`](./03-configure-access-entries-and-kubeconfig.md)  
**Next:** [`../step-03-compute-nodes-and-karpenter/01-create-system-node-group.md`](../step-03-compute-nodes-and-karpenter/01-create-system-node-group.md)

---

## 1. Quick Reference Table (Exact Add-ons & Config)

| # | Add-on Name | Key Configuration Setting | Why Required |
|---|---|---|---|
| 1 | **`Amazon VPC CNI` (`vpc-cni`)** | Optional JSON: `{"env":{"ENABLE_PREFIX_DELEGATION":"true"}}` | Assigns real VPC IPs to Pods (Prefix Delegation increases Pod density per node!) |
| 2 | **`CoreDNS` (`coredns`)** | Default (wait until Step 3 nodes start to turn `Active`) | In-cluster service discovery (`voiceseek-backend.voiceseek-prod.svc.cluster.local`) |
| 3 | **`kube-proxy`** | Default | Routes `ClusterIP` Services via iptables/IPVS |
| 4 | **`Amazon EKS Pod Identity Agent`** | Default | Enables modern **EKS Pod Identity** (replaces complex OIDC IRSA!) |
| 5 | **`Amazon EBS CSI Driver`** | Bind IAM Role with `AmazonEBSCSIDriverPolicy` via Pod Identity | Lets **Jenkins PVC**, Prometheus, & Grafana mount persistent `gp3` EBS volumes! |
| 6 | **`metrics-server`** *(EKS add-on or Helm)* | Default | Powers `kubectl top pods` & **HPA** autoscaling (Step 8) |

---

## 2. Gotchas & Interview Takeaways
* **Why `coredns` & `ebs-csi` stay `Degraded` right now:** Completely expected! There are **0 worker nodes** until **Step 3.1 (`system-ng`)** launches — once nodes join, they turn `Active` automatically.
* **Always set `ENABLE_PREFIX_DELEGATION = true` in production:** Without it, a small `t4g.medium` node caps out at just `17` Pods; with `/28` prefix delegation, it runs `~110` Pods cleanly!

---

## 3. Verification & Immediate Next Step
Confirm all 5–6 add-ons are installed in the **`Add-ons`** tab, then proceed to **[`../step-03-compute-nodes-and-karpenter/01-create-system-node-group.md`](../step-03-compute-nodes-and-karpenter/01-create-system-node-group.md)**.
