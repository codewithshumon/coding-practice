# EKS Step 4 — Mini-Step 4.2: Bind Pod Identity Associations (`create-pod-identity-association`)

**Folder:** `eks/step-04-iam-pod-identity-and-irsa/`  
**Cost:** **`$0.00`**  
**Previous:** [`01-enable-pod-identity-agent-and-roles.md`](./01-enable-pod-identity-agent-and-roles.md)  
**Next:** [`../step-05-data-tier-and-ecr/01-create-ecr-repositories.md`](../step-05-data-tier-and-ecr/01-create-ecr-repositories.md)

---

## 1. Create Namespace & Bind Associations

```bash
kubectl create namespace voiceseek-prod

# Example: Backend Pod Identity Association
aws eks create-pod-identity-association \
  --cluster-name voiceseek-eks-prod \
  --region us-east-2 \
  --namespace voiceseek-prod \
  --service-account backend-sa \
  --role-arn arn:aws:iam::043699392309:role/voiceseek-backend-pod-role

# Example: Jenkins Build Agent Pod Identity Association (passwordless ECR pushes!)
aws eks create-pod-identity-association \
  --cluster-name voiceseek-eks-prod \
  --region us-east-2 \
  --namespace jenkins \
  --service-account jenkins-agent-sa \
  --role-arn arn:aws:iam::043699392309:role/voiceseek-jenkins-agent-role
```

*(Repeat for `dialer-sa`, `aws-load-balancer-controller`, and `external-secrets`!)*

---

## 2. Verification & Next Step
```bash
aws eks list-pod-identity-associations --cluster-name voiceseek-eks-prod --region us-east-2 --output table
```
Then create your container registries in **[`../step-05-data-tier-and-ecr/01-create-ecr-repositories.md`](../step-05-data-tier-and-ecr/01-create-ecr-repositories.md)**.
