# EKS Step 3 — Mini-Step 3.2: Install Karpenter Controller (Helm)

**Phase:** 1 (AWS Console + CLI) | **Folder:** `eks/step-03-compute-nodes-and-karpenter/`  
**Cost:** **`$0.00`** extra software (runs on `system-ng`; launches Graviton Spot nodes only when Pods are `Pending`!)  
**Previous:** [`01-create-system-node-group.md`](./01-create-system-node-group.md)  
**Next:** [`03-configure-ec2nodeclass-and-nodepool.md`](./03-configure-ec2nodeclass-and-nodepool.md)

---

## 1. Prerequisites Checklist (Console)
1. **Cluster SG Tag:** Go to **VPC → Security Groups → find EKS Cluster SG** → Add tag **`karpenter.sh/discovery` = `voiceseek-eks-prod`** *(Private App subnets already tagged in Step 1.2!)*.
2. **Karpenter Node IAM Role (`KarpenterNodeRole-voiceseek-eks-prod`):** Same 4 managed policies as `voiceseek-eks-node-role` (`WorkerNode`, `CNI`, `ECRReadOnly`, `SSM`).
3. **EKS Access Entry:** Add `KarpenterNodeRole-voiceseek-eks-prod` with **Type = `EC2_LINUX`** under **EKS → Access → Access entries**.
4. **Karpenter Controller IAM Role (`KarpenterControllerRole-voiceseek-eks-prod`):** Bind to `karpenter / karpenter` ServiceAccount via **EKS Pod Identity** (least-privilege EC2 RunInstances / TerminateInstances scoped to tag `karpenter.sh/nodepool`!).

---

## 2. Install Karpenter v1.x via Helm

```bash
export KARPENTER_VERSION="1.0.8" # verify latest compatible with your K8s version
helm upgrade --install karpenter oci://public.ecr.aws/karpenter/karpenter \
  --version "${KARPENTER_VERSION}" \
  --namespace karpenter --create-namespace \
  --set "settings.clusterName=voiceseek-eks-prod" \
  --wait
```

*(Production upgrade: also create an SQS interruption queue + EventBridge rules and pass `--set settings.interruptionQueue=...` so Spot nodes drain gracefully 2 min before AWS reclaims them!)*

---

## 3. Verification & Immediate Next Step
```bash
kubectl get pods -n karpenter
```
Confirm Karpenter Pods are **`Running`**, then proceed to **[`03-configure-ec2nodeclass-and-nodepool.md`](./03-configure-ec2nodeclass-and-nodepool.md)**.
