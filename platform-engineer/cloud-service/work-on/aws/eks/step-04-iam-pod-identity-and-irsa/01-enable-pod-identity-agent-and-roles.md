# EKS Step 4 — Mini-Step 4.1: Create Least-Privilege IAM Roles for EKS Pod Identity

**Folder:** `eks/step-04-iam-pod-identity-and-irsa/`  
**Cost:** **`$0.00`**  
**Previous:** [`../step-03-compute-nodes-and-karpenter/03-configure-ec2nodeclass-and-nodepool.md`](../step-03-compute-nodes-and-karpenter/03-configure-ec2nodeclass-and-nodepool.md)  
**Next:** [`02-bind-microservice-service-accounts.md`](./02-bind-microservice-service-accounts.md)

---

## 1. Why EKS Pod Identity (Zero Node Credentials!)
* Set Node Launch Template **`IMDSv2 Hop Limit = 1`** so Pods **cannot steal the EC2 Node IAM Role**!
* Every Pod gets **only its own IAM Role** via the **`eks-pod-identity-agent`** add-on (much simpler trust policy than legacy OIDC IRSA: `pods.eks.amazonaws.com` with `sts:AssumeRole` + `sts:TagSession`).

## 2. Roles Matrix (1 Role Per Microservice / Controller)

| IAM Role Name | Namespace / ServiceAccount | Least-Privilege Scope |
|---|---|---|
| `voiceseek-frontend-pod-role` | `voiceseek-prod / frontend-sa` | **ZERO AWS API access!** |
| `voiceseek-backend-pod-role` | `voiceseek-prod / backend-sa` | `s3:GetObject,PutObject,DeleteObject` on media bucket + KMS |
| `voiceseek-dialer-pod-role` | `voiceseek-prod / dialer-sa` | `s3:GetObject,PutObject` on media bucket (NO delete!) |
| `voiceseek-eso-pod-role` | `external-secrets / external-secrets` | `secretsmanager:GetSecretValue` on `voiceseek/eks/*` + KMS decrypt |
| `voiceseek-jenkins-agent-role` | `jenkins / jenkins-agent-sa` | **`ecr:*` push ONLY to `voiceseek/*` repos** + Cosign KMS sign! |
| `voiceseek-lbc-pod-role` | `kube-system / aws-load-balancer-controller` | Official AWS LBC IAM policy |

---

## 3. Verification & Next Step
Confirm `kubectl get ds -n kube-system eks-pod-identity-agent` is `Running`, then bind associations in **[`02-bind-microservice-service-accounts.md`](./02-bind-microservice-service-accounts.md)**.
