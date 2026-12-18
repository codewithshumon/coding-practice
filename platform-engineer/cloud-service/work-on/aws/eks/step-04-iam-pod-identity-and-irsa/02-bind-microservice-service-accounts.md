# EKS Step 4 — Mini-Step 4.2: Bind Pod Identity Associations (`Console` or `CLI`)

**Phase:** 1 (AWS Console + CLI) | **Folder:** `eks/step-04-iam-pod-identity-and-irsa/`  
**Cost:** **`$0.00`**  
**Where to Go (Console):** **EKS → `voiceseek-eks-prod` → `Access` tab → `Pod Identity associations` → `Create`**  
**Previous:** [`01-enable-pod-identity-agent-and-roles.md`](./01-enable-pod-identity-agent-and-roles.md)  
**Next:** [`../step-05-data-tier-and-ecr/01-create-ecr-repositories.md`](../step-05-data-tier-and-ecr/01-create-ecr-repositories.md)

---

## 1. Quick Reference Table (Create `5` Associations)

| # | Kubernetes Namespace | ServiceAccount Name | IAM Role Name |
|---|---|---|---|
| 1 | `voiceseek-prod` | `backend-sa` | `voiceseek-backend-pod-role` |
| 2 | `voiceseek-prod` | `dialer-sa` | `voiceseek-dialer-pod-role` |
| 3 | `external-secrets` | `external-secrets` | `voiceseek-eso-pod-role` |
| 4 | `kube-system` | `aws-load-balancer-controller` | `voiceseek-lbc-pod-role` |
| 5 | **`jenkins`** | **`jenkins-agent-sa`** | **`voiceseek-jenkins-agent-role`** |

*(Or via CLI — `aws eks create-pod-identity-association --cluster-name voiceseek-eks-prod --namespace <ns> --service-account <sa> --role-arn <arn> --region us-east-2`!)*

---

## 2. Verification & Immediate Next Step
```bash
aws eks list-pod-identity-associations --cluster-name voiceseek-eks-prod --region us-east-2 --output table
```
Confirm all `5` associations appear, then go to **[`../step-05-data-tier-and-ecr/01-create-ecr-repositories.md`](../step-05-data-tier-and-ecr/01-create-ecr-repositories.md)**.
