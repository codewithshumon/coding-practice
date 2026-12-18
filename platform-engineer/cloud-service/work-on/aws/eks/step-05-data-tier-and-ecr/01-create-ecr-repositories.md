# EKS Step 5 — Mini-Step 5.1: Create `3` Immutable Amazon ECR Repositories

**Phase:** 1 (AWS Console + CLI) | **Folder:** `eks/step-05-data-tier-and-ecr/`  
**Cost:** **`$0.00`** up to `500 MB/mo` Free Tier (`$0.10/GB-mo` beyond; lifecycle policy caps storage!)  
**Where to Go (Console):** `Alt+S` → **`ECR`** → **`Repositories` → `Create repository`** (repeat for `frontend`, `backend`, `dialer`)  
**Previous:** [`../step-04-iam-pod-identity-and-irsa/02-bind-microservice-service-accounts.md`](../step-04-iam-pod-identity-and-irsa/02-bind-microservice-service-accounts.md)  
**Next:** [`02-create-rds-and-valkey-in-data-subnets.md`](./02-create-rds-and-valkey-in-data-subnets.md)

---

## 1. Quick Reference Table (Every Field in `Create repository`)

| # | Exact Console Field Name | Exact Value to Put | Cost | Mutability |
|---|---|---|---|---|
| 1 | **Visibility settings** | **`Private`** | `$0.00` | Immutable |
| 2 | **Repository name** | `voiceseek/frontend` · `voiceseek/backend` · `voiceseek/dialer` | `$0.00` | Immutable |
| 3 | **Tag immutability** | **`Enabled` (`IMMUTABLE`)** | `$0.00` | Mutable |
| 4 | **Scan on push** | **`Enabled`** (Basic free scanning!) | **`$0.00`** | Mutable |
| 5 | **KMS encryption** | **`Enabled`** → **`alias/voiceseek-eks-kms`** | Included | Immutable |

*(After creation, add a **Lifecycle Policy** on each repo: expire images when count > **`20`**!)*

---

## 2. Why `IMMUTABLE` Tags Matter with **Jenkins**
* Jenkins tags every container image with its exact short Git SHA (`abc1234`), **never `:latest`**.
* `IMMUTABLE` prevents anyone (or a misconfigured Jenkins retry!) from overwriting a tag already running in production — guaranteeing instant, deterministic rollbacks!

---

## 3. Verification & Immediate Next Step
```bash
aws ecr describe-repositories --region us-east-2 --query 'repositories[*].[repositoryName,repositoryUri,imageTagMutability]' --output table
```
Proceed to **[`02-create-rds-and-valkey-in-data-subnets.md`](./02-create-rds-and-valkey-in-data-subnets.md)**.
