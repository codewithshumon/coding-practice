# Step 5 — Mini-Step 5.1: Create KMS S3 Media Bucket & Isolated Data Security Group

**Folder:** `instructions/step-05-storage-and-managed-data/`  
**Target File:** `../../storage-data.tf`  
**Cost:** S3 = `$0.023/GB-mo` (free while empty) · SG = **`$0.00`**  
**Previous:** [`../step-04-eks-control-plane-and-nodes/03-create-system-node-group-x86.md`](../step-04-eks-control-plane-and-nodes/03-create-system-node-group-x86.md)  
**Next:** [`02-create-rds-postgres-and-valkey.md`](./02-create-rds-postgres-and-valkey.md)

---

## 1. What You Need to Do

Add to `storage-data.tf`:
* `aws_s3_bucket.media` (`voiceseek-eks-media-${account_id}`, `force_destroy = true` for clean teardown!)
  * Block all public access (`ON`)
  * Versioning (`Enabled`)
  * SSE-KMS (`aws_kms_key.eks.arn`) with `bucket_key_enabled = true` (slashes KMS API call fees by 99%!)
* `aws_security_group.db` (`voiceseek-eks-db-sg`):
  * Inbound TCP `5432` (PostgreSQL) & `6379` (Valkey) **strictly from `aws_eks_cluster.this.vpc_config[0].cluster_security_group_id`**!

---

## 2. Why We Are Doing It

* **Zero CIDR guessing:** Referencing the cluster SG ID directly allows both `system-ng-x86` **and** future Karpenter nodes to reach RDS/Valkey securely while blocking everything else.
* **`force_destroy = true`:** Lets `terraform destroy` remove versioned S3 media cleanly with zero manual bucket emptying!

---

## 3. What Will Happen After Doing It

* Media storage and database firewall rules are locked down and ready for RDS & Valkey.
