# EKS Step 5 — Mini-Step 5.1: Create `3` Immutable Amazon ECR Repositories

**Folder:** `eks/step-05-data-tier-and-ecr/`  
**Cost:** **`$0.00`** up to `500 MB/mo` free tier (`$0.10/GB-mo` beyond; lifecycle policy keeps costs tiny!)  
**Previous:** [`../step-04-iam-pod-identity-and-irsa/02-bind-microservice-service-accounts.md`](../step-04-iam-pod-identity-and-irsa/02-bind-microservice-service-accounts.md)  
**Next:** [`02-create-rds-and-valkey-in-data-subnets.md`](./02-create-rds-and-valkey-in-data-subnets.md)

---

## 1. Create All 3 Repositories (Immutable Tags + Scan on Push + Lifecycle)

```bash
for REPO in voiceseek/frontend voiceseek/backend voiceseek/dialer; do
  aws ecr create-repository \
    --repository-name "$REPO" \
    --region us-east-2 \
    --image-tag-mutability IMMUTABLE \
    --image-scanning-configuration scanOnPush=true \
    --encryption-configuration encryptionType=KMS,kmsKey=alias/voiceseek-eks-kms

  aws ecr put-lifecycle-policy \
    --repository-name "$REPO" \
    --region us-east-2 \
    --lifecycle-policy-text '{
      "rules": [{
        "rulePriority": 1,
        "description": "Keep last 20 images",
        "selection": {"tagStatus": "any", "countType": "imageCountMoreThan", "countNumber": 20},
        "action": {"type": "expire"}
      }]
    }'
done
```

## 2. Why `IMMUTABLE` Tags Matter with Jenkins
* Jenkins tags every build with its exact Git commit SHA (`abc1234`), **never `:latest`**. `IMMUTABLE` guarantees no pipeline or attacker can silently overwrite an image tag that is already deployed in production!

---

## 3. Verification & Next Step
Run `aws ecr describe-repositories --region us-east-2 --query 'repositories[*].[repositoryName,repositoryUri]' --output table`, then go to **[`02-create-rds-and-valkey-in-data-subnets.md`](./02-create-rds-and-valkey-in-data-subnets.md)**.
