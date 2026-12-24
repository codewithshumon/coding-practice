# Step 3 — Mini-Step 3.1: Create KMS CMK, EKS Cluster Role & Node IAM Role

**Folder:** `instructions/step-03-iam-kms-and-ecr/`  
**Target File:** `../../iam-kms-ecr.tf`  
**Cost:** KMS CMK `~$1.00/mo` (prorated; `$0.00` once scheduled for deletion) · IAM = **`$0.00`**  
**Previous:** [`../step-02-vpc-and-subnets/03-create-s3-endpoint-and-flow-logs.md`](../step-02-vpc-and-subnets/03-create-s3-endpoint-and-flow-logs.md)  
**Next:** [`02-create-pod-identity-roles-and-policies.md`](./02-create-pod-identity-roles-and-policies.md)

---

## 1. What You Need to Do

Add to `iam-kms-ecr.tf`:
* `aws_kms_key.eks` (`enable_key_rotation = true`, `deletion_window_in_days = 7`) + `aws_kms_alias.eks` (`alias/voiceseek-eks-kms`)
* `aws_iam_role.cluster` (`eks.amazonaws.com` trust + `AmazonEKSClusterPolicy` + `AmazonEKSVPCResourceController`)
* `aws_iam_role.node` (`ec2.amazonaws.com` trust + `AmazonEKSWorkerNodePolicy`, `AmazonEKS_CNI_Policy`, `AmazonEC2ContainerRegistryReadOnly`, `AmazonSSMManagedInstanceCore`)

---

## 2. Why We Are Doing It

* **Single CMK encrypts every layer:** EKS `etcd` secrets, EBS `gp3` PVCs, ECR images, RDS, Valkey, S3 media, and Secrets Manager — with annual key rotation enabled automatically.
* **`AmazonSSMManagedInstanceCore` on nodes:** Gives zero-SSH emergency shell access via AWS Systems Manager Session Manager without opening port `22`.

---

## 3. What Will Happen After Doing It

* `eks-cluster.tf` can immediately launch the encrypted control plane and managed node group with zero manual IAM setup.
