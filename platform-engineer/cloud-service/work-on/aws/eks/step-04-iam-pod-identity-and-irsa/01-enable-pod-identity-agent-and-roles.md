# EKS Step 4 — Mini-Step 4.1: Create Least-Privilege IAM Roles for EKS Pod Identity

**Phase:** 1 (AWS Console + CLI) | **Folder:** `eks/step-04-iam-pod-identity-and-irsa/`  
**Cost:** **`$0.00`**  
**Where to Go:** `Alt+S` → **`IAM`** → **`Roles`** → **`Create role`** → **`Custom trust policy`**  
**Previous:** [`../step-03-compute-nodes-and-karpenter/03-configure-ec2nodeclass-and-nodepool.md`](../step-03-compute-nodes-and-karpenter/03-configure-ec2nodeclass-and-nodepool.md)  
**Next:** [`02-bind-microservice-service-accounts.md`](./02-bind-microservice-service-accounts.md)

---

## 1. Standard EKS Pod Identity Trust Policy (Same for ALL Roles!)
```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "AllowEksAuthToAssumeRoleForPodIdentity",
      "Effect": "Allow",
      "Principal": { "Service": "pods.eks.amazonaws.com" },
      "Action": ["sts:AssumeRole", "sts:TagSession"]
    }
  ]
}
```
*(Why much better than legacy IRSA? No OIDC provider thumbprint juggling, no huge IAM trust-policy edits per cluster, and works cleanly across multiple clusters!)*

---

## 2. Quick Reference Table — Least-Privilege Roles Matrix

| # | Role Name | Namespace / ServiceAccount | Exact Permissions Scope | Cost |
|---|---|---|---|---|
| 1 | *(None needed)* | `voiceseek-prod / frontend-sa` | **ZERO AWS API access!** | `$0.00` |
| 2 | `voiceseek-backend-pod-role` | `voiceseek-prod / backend-sa` | `s3:GetObject,PutObject,DeleteObject` on `voiceseek-eks-media-*` + KMS | `$0.00` |
| 3 | `voiceseek-dialer-pod-role` | `voiceseek-prod / dialer-sa` | `s3:GetObject,PutObject` on `voiceseek-eks-media-*` (NO delete!) | `$0.00` |
| 4 | `voiceseek-eso-pod-role` | `external-secrets / external-secrets` | `secretsmanager:GetSecretValue` on `voiceseek/eks/*` + KMS decrypt | `$0.00` |
| 5 | `voiceseek-jenkins-agent-role` | `jenkins / jenkins-agent-sa` | **`ecr:*` push ONLY to `repository/voiceseek/*`** + Cosign KMS sign! | `$0.00` |
| 6 | `voiceseek-lbc-pod-role` | `kube-system / aws-load-balancer-controller` | Official AWS Load Balancer Controller IAM Policy | `$0.00` |

---

## 3. Verification & Immediate Next Step
Confirm `kubectl get ds -n kube-system eks-pod-identity-agent` shows **`Running`**, then bind associations in **[`02-bind-microservice-service-accounts.md`](./02-bind-microservice-service-accounts.md)**.
