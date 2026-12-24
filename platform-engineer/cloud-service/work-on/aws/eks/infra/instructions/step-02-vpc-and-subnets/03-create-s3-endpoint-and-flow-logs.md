# Step 2 — Mini-Step 2.3: Add S3 Gateway Endpoint & Optional VPC Flow Logs

**Folder:** `instructions/step-02-vpc-and-subnets/`  
**Target File:** `../../vpc.tf`  
**Cost:** S3 Gateway Endpoint = **`$0.00`** · Flow Logs = `$0.00` while `enable_vpc_flow_logs = false`  
**Previous:** [`02-create-igw-nat-and-route-tables.md`](./02-create-igw-nat-and-route-tables.md)  
**Next:** [`../step-03-iam-kms-and-ecr/01-create-kms-cmk-and-cluster-node-roles.md`](../step-03-iam-kms-and-ecr/01-create-kms-cmk-and-cluster-node-roles.md)

---

## 1. What You Need to Do

Add:
* `aws_vpc_endpoint.s3` (`vpc_endpoint_type = "Gateway"`) attached to `private_app` and `data_isolated` route tables.
* Optional `aws_flow_log.this` gated by `count = var.enable_vpc_flow_logs ? 1 : 0` (disabled by default to save CloudWatch ingest cost in labs).

---

## 2. Why We Are Doing It

* **S3 Gateway Endpoint is `$0.00` and saves NAT data charges:** ECR image layers are stored in S3 — routing S3 traffic directly over AWS's private backbone eliminates NAT Gateway `$0.045/GB` processing fees on every `docker`/`BuildKit` pull!

---

## 3. What Will Happen After Doing It

* Every ECR pull and S3 media upload/download from EKS bypasses the NAT Gateway automatically with zero extra hourly cost.
