# Step 3 — Mini-Step 3.2: Run `terraform apply tfplan` (Provision AWS Stack)

**Folder:** `push-aws/step-03-plan-and-apply/`  
**Cost:** Starts hourly billing (`~$1.50–$2.00/day` for NAT GW, ALBs, WAF, RDS, Valkey & 3 × `t4g.micro`, minus Free Tier credits)  
**Previous:** [`01-run-terraform-plan.md`](./01-run-terraform-plan.md)  
**Next:** [`03-inspect-terraform-outputs.md`](./03-inspect-terraform-outputs.md)

---

## 1. What You Need to Do

Apply the reviewed plan:

```bash
cd /mnt/D/acoscale-company/voiceseek/infra
terraform apply tfplan
rm -f tfplan
```

*(Note: Wait ~15–20 minutes — RDS PostgreSQL and ElastiCache Valkey take the longest to provision. Note also: if `voiceseek-prod-kms` was scheduled for deletion less than 7 days ago, its alias `alias/voiceseek-prod-kms` is fine, only conflicting names like an unpurged Secrets Manager secret would need `recovery_window_in_days = 0`, which we already set! Also note: if your SNS budget or `voiceseek-monthly-budget` already exists in AWS from Step 10, either delete the old budget/SNS topic in Console first OR run `terraform import aws_sns_topic.billing_alerts ...` and `terraform import aws_budgets_budget.monthly ...` so Terraform adopts them instead of saying `AlreadyExists`!)*

---

## 2. Why We Are Doing It

* `terraform apply tfplan` reads the dependency graph across `vpc.tf` → `security-waf.tf` → `iam-kms-secrets.tf` → `storage-data.tf` → `alb-asg.tf` → `ci-cd-budget.tf` and sends real AWS API calls (`CreateVpc`, `CreateDbInstance`, `CreateLoadBalancer`, `CreateAutoScalingGroup`, etc.) in parallel where safe and strictly in order where dependent.
* Removing `tfplan` afterward avoids leaving a binary plan file containing `var.db_password` sitting on disk.

---

## 3. What Will Happen After Doing It

* All VPC, Security, IAM/KMS, S3, RDS, Valkey, ALB, ASG, CodeBuild, CodePipeline, SNS, and Budget resources are live in `us-east-2`.
* Terraform writes **`terraform.tfstate`** (git-ignored!) mapping every `.tf` resource to its real AWS ID/ARN.
* Prints `Apply complete! Resources: ~80 added, 0 changed, 0 destroyed.` followed by `Outputs:`.
* *(Expected temporary behavior on ASGs: `frontend`, `backend`, and `dialer` EC2s boot right now, try downloading `bundle.tar.gz` from the still-empty `deploy-artifacts` S3 bucket, and fail until Step 5 runs CodePipeline! That is normal — Step 4 & Step 5 fix that cleanly.)*
