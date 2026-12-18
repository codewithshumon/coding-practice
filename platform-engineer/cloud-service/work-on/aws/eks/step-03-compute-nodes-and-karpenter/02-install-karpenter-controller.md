# EKS Step 3 — Mini-Step 3.2: Install Karpenter Controller (Helm)

**Folder:** `eks/step-03-compute-nodes-and-karpenter/`  
**Cost:** **`$0.00`** extra software (runs on `system-ng`; provisions cheap Spot/On-Demand app nodes only when Pods are `Pending`!)  
**Previous:** [`01-create-system-node-group.md`](./01-create-system-node-group.md)  
**Next:** [`03-configure-ec2nodeclass-and-nodepool.md`](./03-configure-ec2nodeclass-and-nodepool.md)

---

## 1. Prerequisites
* IAM Role **`KarpenterControllerRole-voiceseek-eks-prod`** bound via **EKS Pod Identity** (`kube-system` / `karpenter` ServiceAccount).
* IAM Role **`KarpenterNodeRole-voiceseek-eks-prod`** (Instance Profile created automatically by Karpenter `EC2NodeClass`!).
* EKS Access Entry for `KarpenterNodeRole-voiceseek-eks-prod` (`Type = EC2_LINUX`).
* Private App subnets & cluster security group tagged **`karpenter.sh/discovery: voiceseek-eks-prod`**.

## 2. Install Karpenter v1.x via Helm

```bash
export KARPENTER_VERSION="1.0.8" # verify latest compatible with your K8s minor version
helm upgrade --install karpenter oci://public.ecr.aws/karpenter/karpenter \
  --version "${KARPENTER_VERSION}" \
  --namespace karpenter --create-namespace \
  --set "settings.clusterName=voiceseek-eks-prod" \
  --set "serviceAccount.annotations={}" \
  --wait
```

## 3. Gotchas
* **Spot Interruption Handling:** In production, pass `settings.interruptionQueue` pointing to an SQS queue fed by EventBridge Spot interruption notices so Karpenter cordons/drains nodes **2 minutes before** AWS reclaims Spot capacity!

---

## 4. Verification & Next Step
Run `kubectl get pods -n karpenter`, then configure node templates in **[`03-configure-ec2nodeclass-and-nodepool.md`](./03-configure-ec2nodeclass-and-nodepool.md)**.
