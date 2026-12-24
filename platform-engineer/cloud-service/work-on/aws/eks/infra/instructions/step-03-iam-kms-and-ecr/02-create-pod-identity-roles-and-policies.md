# Step 3 — Mini-Step 3.2: Create All 7 EKS Pod Identity Roles (Incl. EBS KMS Fix!)

**Folder:** `instructions/step-03-iam-kms-and-ecr/`  
**Target File:** `../../iam-kms-ecr.tf`  
**Cost:** **`$0.00`**  
**Previous:** [`01-create-kms-cmk-and-cluster-node-roles.md`](./01-create-kms-cmk-and-cluster-node-roles.md)  
**Next:** [`03-create-three-ecr-repositories.md`](./03-create-three-ecr-repositories.md)

---

## 1. What You Need to Do

Create **7 least-privilege IAM roles** all trusting **`pods.eks.amazonaws.com`** (`sts:AssumeRole` + `sts:TagSession`):
1. `voiceseek-ebs-csi-pod-role` — `AmazonEBSCSIDriverPolicy` **+ inline `VoiceSeekEBSCsiKMSPolicy` (`CreateGrant` with `kms:GrantIsForAWSResource = "true"` + Encrypt/Decrypt/GenerateDataKey\* on `aws_kms_key.eks.arn`)!**
2. `KarpenterControllerRole-${var.cluster_name}` — scoped EC2/SSM/IAM/SQS policy + `KarpenterNodeRole-${var.cluster_name}` (`ec2.amazonaws.com` + EKS Access Entry!)
3. `voiceseek-backend-pod-role` — S3 read/write/delete + KMS on media bucket
4. `voiceseek-dialer-pod-role` — S3 read/write (**NO `s3:DeleteObject`**!) + KMS
5. `voiceseek-eso-pod-role` — `secretsmanager:GetSecretValue` scoped to `voiceseek/eks/*` + KMS decrypt
6. `voiceseek-lbc-pod-role` — official AWS Load Balancer Controller IAM policy (fetched via `http` data source or pinned JSON!)
7. `voiceseek-jenkins-agent-role` — ECR push scoped strictly to `voiceseek/*`

---

## 2. Why We Are Doing It

* **Fixes the Phase 1 `InvalidVolume.NotFound` bug permanently:** AWS's managed `AmazonEBSCSIDriverPolicy` does **not** grant permissions on customer-managed KMS keys! Baking `VoiceSeekEBSCsiKMSPolicy` into Terraform guarantees `pvc/jenkins` binds cleanly on the very first run.
* **Zero static AWS keys anywhere:** Every controller and microservice authenticates through short-lived, auto-rotating Pod Identity STS tokens.

---

## 3. What Will Happen After Doing It

* In `eks-cluster.tf`, `aws_eks_pod_identity_association` binds all 7 `(namespace, serviceAccount)` pairs automatically.
