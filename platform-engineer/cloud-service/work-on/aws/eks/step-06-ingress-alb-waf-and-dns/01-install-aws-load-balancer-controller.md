# EKS Step 6 — Mini-Step 6.1: Install AWS Load Balancer Controller (Helm)

**Folder:** `eks/step-06-ingress-alb-waf-and-dns/`  
**Cost:** **`$0.00`** extra software (provisions ALBs only when Kubernetes `Ingress` objects exist!)  
**Previous:** [`../step-05-data-tier-and-ecr/03-create-secrets-and-s3-media.md`](../step-05-data-tier-and-ecr/03-create-secrets-and-s3-media.md)  
**Next:** [`02-attach-acm-waf-and-ingress.md`](./02-attach-acm-waf-and-ingress.md)

---

## 1. Install AWS LBC (Using Pod Identity Role `voiceseek-lbc-pod-role`)

```bash
helm repo add eks https://aws.github.io/eks-charts
helm repo update
helm upgrade --install aws-load-balancer-controller eks/aws-load-balancer-controller \
  -n kube-system \
  --set clusterName=voiceseek-eks-prod \
  --set serviceAccount.create=true \
  --set serviceAccount.name=aws-load-balancer-controller \
  --set region=us-east-2 \
  --set vpcId=<YOUR_EKS_VPC_ID> \
  --wait
```

## 2. Verification & Next Step
```bash
kubectl get deployment -n kube-system aws-load-balancer-controller
```
Confirm `2/2` (or `1/1`) Ready, then go to **[`02-attach-acm-waf-and-ingress.md`](./02-attach-acm-waf-and-ingress.md)**.
