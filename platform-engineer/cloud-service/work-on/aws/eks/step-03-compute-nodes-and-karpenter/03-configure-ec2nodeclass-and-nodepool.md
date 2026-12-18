# EKS Step 3 — Mini-Step 3.3: Configure `EC2NodeClass` & `NodePool` (Graviton Spot + On-Demand)

**Phase:** 1 (AWS Console + CLI) | **Folder:** `eks/step-03-compute-nodes-and-karpenter/`  
**Cost:** **`$0.00`** until app Pods are `Pending` (**`45–65%`** cheaper than static x86 node groups!)  
**Previous:** [`02-install-karpenter-controller.md`](./02-install-karpenter-controller.md)  
**Next:** [`../step-04-iam-pod-identity-and-irsa/01-enable-pod-identity-agent-and-roles.md`](../step-04-iam-pod-identity-and-irsa/01-enable-pod-identity-agent-and-roles.md)

---

## 1. Quick Reference Table — Key Fields

| Resource | Field | Value | Why |
|---|---|---|---|
| `EC2NodeClass` | `amiSelectorTerms` | `alias: al2023@latest` | Always uses latest patched Amazon Linux 2023 ARM64 AMI |
| `EC2NodeClass` | `subnetSelectorTerms` | `karpenter.sh/discovery: voiceseek-eks-prod` | Launches only inside Private App subnets (`2a/2b/2c`) |
| `EC2NodeClass` | `blockDeviceMappings` | `30Gi`, `gp3`, `encrypted: true` | Encrypted root disk on every ephemeral node |
| `NodePool` | `kubernetes.io/arch` | `["arm64"]` | AWS Graviton (better price/performance!) |
| `NodePool` | `karpenter.sh/capacity-type` | `["spot", "on-demand"]` | Prefers cheap Spot, falls back to On-Demand automatically |
| `NodePool` | `consolidationPolicy` | `WhenEmptyOrUnderutilized` (`consolidateAfter: 30s`) | Terminates/bin-packs idle nodes automatically to cut waste! |
| `NodePool` | `limits` | `cpu: "16"`, `memory: 32Gi` | Hard cost ceiling against runaway scaling bugs! |

---

## 2. Apply Manifest (`karpenter-nodepool.yaml`)

```yaml
apiVersion: karpenter.k8s.aws/v1
kind: EC2NodeClass
metadata:
  name: voiceseek-default
spec:
  amiSelectorTerms:
    - alias: al2023@latest
  role: KarpenterNodeRole-voiceseek-eks-prod
  subnetSelectorTerms:
    - tags:
        karpenter.sh/discovery: voiceseek-eks-prod
  securityGroupSelectorTerms:
    - tags:
        karpenter.sh/discovery: voiceseek-eks-prod
  blockDeviceMappings:
    - deviceName: /dev/xvda
      ebs:
        volumeSize: 30Gi
        volumeType: gp3
        encrypted: true
---
apiVersion: karpenter.sh/v1
kind: NodePool
metadata:
  name: voiceseek-apps
spec:
  template:
    spec:
      nodeClassRef:
        group: karpenter.k8s.aws
        kind: EC2NodeClass
        name: voiceseek-default
      requirements:
        - key: kubernetes.io/arch
          operator: In
          values: ["arm64"]
        - key: karpenter.sh/capacity-type
          operator: In
          values: ["spot", "on-demand"]
        - key: karpenter.k8s.aws/instance-family
          operator: In
          values: ["t4g", "c7g", "m7g"]
  disruption:
    consolidationPolicy: WhenEmptyOrUnderutilized
    consolidateAfter: 30s
  limits:
    cpu: "16"
    memory: 32Gi
```

---

## 3. Verification & Immediate Next Step
```bash
kubectl apply -f karpenter-nodepool.yaml
kubectl get ec2nodeclass,nodepool
```
Then move to **[`../step-04-iam-pod-identity-and-irsa/01-enable-pod-identity-agent-and-roles.md`](../step-04-iam-pod-identity-and-irsa/01-enable-pod-identity-agent-and-roles.md)**.
