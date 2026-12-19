# EKS Step 3 — Mini-Step 3.3: Configure `EC2NodeClass` & `NodePool` (Free Plan + Prod Reference)

**Phase:** 1 (AWS Console + CLI) | **Folder:** `eks/step-03-compute-nodes-and-karpenter/`  
**Cost:** **`$0.00`** until app Pods are `Pending` *(Free Plan pins to `c7i-flex.large` / `m7i-flex.large`; paid prod uses Graviton Spot for **45–65%** savings!)*  
**Previous:** [`02-install-karpenter-controller.md`](./02-install-karpenter-controller.md)  
**Next:** [`../step-04-iam-pod-identity-and-irsa/01-enable-pod-identity-agent-and-roles.md`](../step-04-iam-pod-identity-and-irsa/01-enable-pod-identity-agent-and-roles.md)

---

## 1. Quick Reference Table — Key Fields

| Resource | Field | Lab (AWS Free Plan) | Real Paid Production |
|---|---|---|---|
| `EC2NodeClass` | `amiSelectorTerms` | `alias: al2023@latest` | `alias: al2023@latest` |
| `EC2NodeClass` | `subnetSelectorTerms` | `karpenter.sh/discovery: voiceseek-eks-prod` | Same (Private App subnets) |
| `EC2NodeClass` | `securityGroupSelectorTerms` | `karpenter.sh/discovery: voiceseek-eks-prod` | Same (EKS Cluster SG) |
| `EC2NodeClass` | `metadataOptions` | `httpTokens: required`, `httpPutResponseHopLimit: 1` | Same (blocks Pod IMDS credential theft!) |
| `EC2NodeClass` | `blockDeviceMappings` | `30Gi`, `gp3`, `encrypted: true` | Same (+ CMK `kmsKeyID`) |
| `NodePool` | `kubernetes.io/arch` | `["amd64"]` (`x86_64`) | `["arm64"]` (Graviton) or mixed |
| `NodePool` | `instance-type` / `family` | **`["c7i-flex.large", "m7i-flex.large"]`** *(Free-Tier eligible!)* | `instance-family: ["t4g", "c7g", "m7g"]` |
| `NodePool` | `karpenter.sh/capacity-type` | `["on-demand"]` *(Free Plan guardrail)* | `["spot", "on-demand"]` |
| `NodePool` | `consolidationPolicy` | `WhenEmptyOrUnderutilized` (`consolidateAfter: 30s`) | Same (`30s–5m`) |
| `NodePool` | `limits` | `cpu: "8"`, `memory: 16Gi` | `cpu: "32"`, `memory: 64Gi` |

---

## 2. Apply Lab Manifest (`karpenter-nodepool.yaml` — AWS Free Plan Safe)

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
  metadataOptions:
    httpEndpoint: enabled
    httpProtocolIPv6: disabled
    httpPutResponseHopLimit: 1
    httpTokens: required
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
          values: ["amd64"]
        - key: karpenter.sh/capacity-type
          operator: In
          values: ["on-demand"]
        - key: node.kubernetes.io/instance-type
          operator: In
          values: ["c7i-flex.large", "m7i-flex.large"]
  disruption:
    consolidationPolicy: WhenEmptyOrUnderutilized
    consolidateAfter: 30s
  limits:
    cpu: "8"
    memory: 16Gi
```

---

## 3. Live Test & Scale-Down Verification
```bash
kubectl apply -f karpenter-nodepool.yaml
kubectl get ec2nodeclass,nodepool

# Trigger a real Karpenter EC2 launch (< $0.01 for a 3-min test!)
cat <<'EOF' | kubectl apply -f -
apiVersion: apps/v1
kind: Deployment
metadata:
  name: inflate-test
spec:
  replicas: 1
  selector:
    matchLabels:
      app: inflate
  template:
    metadata:
      labels:
        app: inflate
    spec:
      nodeSelector:
        karpenter.sh/nodepool: voiceseek-apps
      containers:
        - name: inflate
          image: public.ecr.aws/eks-distro/kubernetes/pause:3.9
          resources:
            requests:
              cpu: "1"
              memory: 1Gi
EOF

# Watch Karpenter launch a fresh c7i-flex.large in ~45s!
kubectl get nodeclaims -w

# After verifying Ready + Running, DELETE to watch Karpenter terminate it automatically!
kubectl delete deployment inflate-test
```

---

## 4. Real Paid Production Variant (`arm64` Graviton + Spot)
In a non–Free-Plan AWS account, swap `requirements` to:
```yaml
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
```

Next: **[`../step-04-iam-pod-identity-and-irsa/01-enable-pod-identity-agent-and-roles.md`](../step-04-iam-pod-identity-and-irsa/01-enable-pod-identity-agent-and-roles.md)**.
