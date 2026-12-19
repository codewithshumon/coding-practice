# EKS Step 3 — Mini-Step 3.2: Install Karpenter Controller (Helm)

**Phase:** 1 (AWS Console + CLI) | **Folder:** `eks/step-03-compute-nodes-and-karpenter/`  
**Cost:** **`$0.00`** extra software (runs on `system-ng-x86`; launches nodes only when Pods are `Pending`!)  
**Previous:** [`01-create-system-node-group.md`](./01-create-system-node-group.md)  
**Next:** [`03-configure-ec2nodeclass-and-nodepool.md`](./03-configure-ec2nodeclass-and-nodepool.md)

---

## 1. Prerequisites Checklist (4 Quick Setup Steps — `$0.00`)
1. **Cluster SG Tag:** Tag the **EKS Cluster Security Group** with **`karpenter.sh/discovery` = `voiceseek-eks-prod`** *(Private App subnets were already tagged in Step 2.4!)*.
2. **Karpenter Node IAM Role (`KarpenterNodeRole-voiceseek-eks-prod`):** `EC2` trust policy + same 4 managed policies as `voiceseek-eks-node-role`:
   - `AmazonEKSWorkerNodePolicy`
   - `AmazonEKS_CNI_Policy`
   - `AmazonEC2ContainerRegistryReadOnly`
   - `AmazonSSMManagedInstanceCore`
3. **EKS Access Entry:** Add `KarpenterNodeRole-voiceseek-eks-prod` with **Type = `EC2_LINUX`** under **EKS → Access → Access entries** (so nodes launched by Karpenter are authorized to join `voiceseek-eks-prod`!).
4. **Karpenter Controller IAM Role (`KarpenterControllerRole-voiceseek-eks-prod`):** `pods.eks.amazonaws.com` trust policy (`EKS - Pod Identity`), bound to **`karpenter / karpenter`** ServiceAccount via **EKS Pod Identity** (grants `ec2:CreateFleet`, `RunInstances`, `TerminateInstances`, `iam:PassRole` on `KarpenterNodeRole`, `eks:DescribeCluster`, `pricing:GetProducts`, `ssm:GetParameter`, etc.).

---

## 2. Check Latest Karpenter Version & Install via Helm

*(Always verify the latest Karpenter release compatible with your EKS Kubernetes version — here `1.37`!)*

```bash
export CLUSTER_NAME="voiceseek-eks-prod"
export AWS_REGION="us-east-2"
export KARPENTER_VERSION="1.11.0" # check latest compatible release for K8s 1.37

# Install Karpenter CRDs + Controller into 'karpenter' namespace
helm upgrade --install karpenter oci://public.ecr.aws/karpenter/karpenter \
  --version "${KARPENTER_VERSION}" \
  --namespace karpenter --create-namespace \
  --set "settings.clusterName=${CLUSTER_NAME}" \
  --set "controller.resources.requests.cpu=250m" \
  --set "controller.resources.requests.memory=512Mi" \
  --set "controller.resources.limits.memory=1Gi" \
  --set "replicas=1" \
  --wait
```

*(Note: Production clusters run `replicas=2` + SQS Spot Interruption Queue `--set settings.interruptionQueue=...` so Spot nodes drain gracefully 2 min before AWS reclaims them! In our Free Plan lab, `replicas=1` saves RAM on `c7i-flex.large`.)*

---

## 3. Verification & Immediate Next Step
```bash
kubectl get pods -n karpenter
kubectl get crds | grep karpenter
```
Confirm Karpenter Pod is **`Running`** and CRDs (`ec2nodeclasses`, `nodepools`, `nodeclaims`) exist, then proceed to **[`03-configure-ec2nodeclass-and-nodepool.md`](./03-configure-ec2nodeclass-and-nodepool.md)**.
