# Step 4 — Mini-Step 4.1: Create EKS `1.37` Control Plane & Access Entries

**Folder:** `instructions/step-04-eks-control-plane-and-nodes/`  
**Target File:** `../../eks-cluster.tf`  
**Cost:** **`$0.10/hr`** (`~$73/mo` while running, `$0.00` when destroyed)  
**Previous:** [`../step-03-iam-kms-and-ecr/03-create-three-ecr-repositories.md`](../step-03-iam-kms-and-ecr/03-create-three-ecr-repositories.md)  
**Next:** [`02-install-managed-addons-and-pod-identity.md`](./02-install-managed-addons-and-pod-identity.md)

---

## 1. What You Need to Do

Define `aws_eks_cluster.this` in `eks-cluster.tf`:
* `version = var.kubernetes_version` (`1.37`), `upgrade_policy { support_type = "STANDARD" }` (avoids Extended Support `$0.60/hr`!)
* `access_config { authentication_mode = "API", bootstrap_cluster_creator_admin_permissions = true }`
* `vpc_config` using **only the 3 `private_app` subnets** (`endpoint_public_access = true`, `endpoint_private_access = true`)
* `encryption_config { resources = ["secrets"], provider { key_arn = aws_kms_key.eks.arn } }`
* `enabled_cluster_log_types = ["api", "audit", "authenticator"]`
* Tag the cluster security group with `karpenter.sh/discovery = var.cluster_name` (`aws_ec2_tag`) so Karpenter discovers it automatically!
* Add `aws_eks_access_entry` for `KarpenterNodeRole-${var.cluster_name}` (`type = "EC2_LINUX"`)!

---

## 2. Why We Are Doing It

* **`authentication_mode = "API"`:** Replaces legacy `aws-auth` ConfigMap edits with clean, auditable AWS IAM Access Entries.
* **KMS `etcd` encryption:** Encrypts Kubernetes Secrets at rest using your CMK.
* **`aws_ec2_tag` on cluster SG:** Without `karpenter.sh/discovery`, Karpenter cannot attach the cluster security group to newly launched EC2 nodes.

---

## 3. What Will Happen After Doing It

* Control plane comes online (~10 min) with KMS-encrypted secrets, CloudWatch API/audit logs, and Karpenter discovery tags ready.
