# Step 4 — Mini-Step 4.2: Create 3 EC2 Roles, Instance Profiles & Policies (`iam-kms-secrets.tf`)

**Folder:** `instructions/step-04-iam-kms-and-secrets/`  
**Target File:** [`../../iam-kms-secrets.tf`](../../iam-kms-secrets.tf) (`L1-L60`, `L150-L250`)  
**Cost:** `$0.00` (IAM Roles & Policies are always free)  
**Previous:** [`01-create-kms-cmk-and-asg-grant.md`](./01-create-kms-cmk-and-asg-grant.md)  
**Next:** [`03-create-secrets-containers-and-ssm-params.md`](./03-create-secrets-containers-and-ssm-params.md)

---

## 1. What You Need to Do

1. Create `aws_iam_role.ec2` and explicit **`aws_iam_instance_profile.ec2`** (`for_each = local.ec2_tiers`) for `frontend`, `backend`, and `dialer`.
2. Attach `AmazonSSMManagedInstanceCore` + `CloudWatchAgentServerPolicy` uniformly using `setproduct(...)` in `aws_iam_role_policy_attachment.ec2_managed`.
3. Build tier-isolated inline policies via `data "aws_iam_policy_document" "ec2_scoped"` + `dynamic "statement"` with **`kms:ViaService`** conditions.

---

## 2. Why We Are Doing It

* **Explicit `aws_iam_instance_profile`:** Unlike AWS Console, Terraform does not auto-create Instance Profiles — `aws_launch_template` (`Step 6`) requires an Instance Profile ARN, not a Role ARN.
* **Strict Least Privilege (`kms:ViaService`):** `frontend` cannot call Secrets Manager or touch `media` S3; `dialer` can read `db*`/`telephony*` secrets (never `jwt`) and cannot `DeleteObject` in `media`.

---

## 3. What Will Happen After Doing It

* Each EC2 tier receives only the exact S3 prefixes, Secrets Manager paths, SSM paths, and KMS service grants required for its workload.
