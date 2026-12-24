# Step 3 — Mini-Step 3.3: Create 3 Immutable, KMS-Encrypted ECR Repositories

**Folder:** `instructions/step-03-iam-kms-and-ecr/`  
**Target File:** `../../iam-kms-ecr.tf`  
**Cost:** `$0.10/GB-month` stored (free under 500 MB Free Tier)  
**Previous:** [`02-create-pod-identity-roles-and-policies.md`](./02-create-pod-identity-roles-and-policies.md)  
**Next:** [`../step-04-eks-control-plane-and-nodes/01-create-eks-control-plane-and-access.md`](../step-04-eks-control-plane-and-nodes/01-create-eks-control-plane-and-access.md)

---

## 1. What You Need to Do

Create `aws_ecr_repository.app` using `for_each = toset(["voiceseek/frontend", "voiceseek/backend", "voiceseek/dialer"])`:
* `image_tag_mutability = "IMMUTABLE"` (blocks overwriting `:2986eb9` tags!)
* `encryption_configuration { encryption_type = "KMS", kms_key = aws_kms_key.eks.arn }`
* `image_scanning_configuration { scan_on_push = true }`
* `force_delete = true` (so `terraform destroy` cleans up pushed images without failing!)
* `aws_ecr_lifecycle_policy` keeping only the last **10** images per repo to control storage cost.

---

## 2. Why We Are Doing It

* **Immutable tags:** Guarantees rollback always points to the exact tested container digest — never a silently overwritten `:latest`.
* **`force_delete = true`:** In Phase 1 teardown we passed `--force` manually; Terraform handles it automatically on `terraform destroy`.

---

## 3. What Will Happen After Doing It

* Jenkins Rootless BuildKit agents immediately have 3 encrypted, immutable registries ready to receive builds.
