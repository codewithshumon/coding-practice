# Mini-Step T7: CodeBuild, CodePipeline V2, SNS Billing Alerts, AWS Budget & Outputs

**Track:** Traditional EC2 Without Docker — Terraform IaC Blueprint (`ec2/infra/`)  
**Mini-Step:** `T7` of `T7` *(Final Layer — Complete Stack Ready to Validate!)*  
**Code Locations (Kept in Sync):**
- `/mnt/D/acoscale-company/voiceseek/infra/ci-cd-budget.tf` & `outputs.tf`
- `/mnt/D/coding-practice/platform-engineer/cloud-service/work-on/aws/ec2/infra/ci-cd-budget.tf` & `outputs.tf`  
**Previous:** [`06-alb-launch-templates-and-asg.md`](./06-alb-launch-templates-and-asg.md) (`alb-asg.tf`)

---

## Quick Reference Table (`ci-cd-budget.tf` & `outputs.tf`)

| Resource Block | What It Provisions | Key Production Practice |
|---|---|---|
| `aws_iam_role.codebuild` + `aws_codebuild_project.pipeline` (`for_each`) | ARM64 `voiceseek-prod-build` + `voiceseek-prod-deploy` (`aws/codebuild/amazonlinux-aarch64-standard:3.0`) | Scopes `autoscaling:StartInstanceRefresh` strictly to `[for asg in aws_autoscaling_group.tiers : asg.arn]` while allowing `*` on read-only `Describe*`. |
| `aws_iam_role.codepipeline` + `aws_codepipeline.main` | CodePipeline **V2** (`QUEUED` mode) with 3 stages: `Source` (CodeConnections) → `Build` → `Deploy` | Reuses `deploy_artifacts` KMS S3 bucket as `artifact_store` so no stray default `codepipeline-*` bucket is created. |
| `aws_sns_topic.billing_alerts` + `aws_sns_topic_policy` + `subscription` | Standard SNS topic (`$0` encryption disabled) + `budgets.amazonaws.com` policy + Email subscription | Includes `aws:SourceAccount` + `aws:SourceArn` confused-deputy conditions so AWS Budgets can publish reliably. |
| `aws_budgets_budget.monthly` | Monthly `COST` budget (`var.monthly_budget_limit_usd`) with `dynamic "notification"` (`50%` Actual, `80%` Actual, `100%` Forecasted) | `depends_on = [aws_sns_topic_policy.billing_alerts]` ensures the SNS permission exists before Budgets validates the topic! |
| `outputs.tf` | Prints `public_alb_dns_name`, `internal_dialer_alb_dns_name`, `rds_endpoint`, `valkey_primary_endpoint`, buckets, ASGs, SNS ARN | Gives you the exact DNS target to paste into Namecheap right after `terraform apply`. |

---

## Final Local Verification Commands (`$0.00` — Zero AWS Resources Created)

Run these inside `/mnt/D/acoscale-company/voiceseek/infra` to validate the **complete `T1`–`T7` stack**:

```bash
cd /mnt/D/acoscale-company/voiceseek/infra
terraform fmt -check
terraform validate
```

### Optional Dry-Run Preview (`$0.00` — Only If You Want to Inspect `terraform plan`)
If you want to see the full resource dependency plan without creating anything in AWS:

```bash
cp terraform.tfvars.example terraform.tfvars
export TF_VAR_db_password="PreviewOnlyNotApplied123!"
terraform plan
```

> **Cost Reminder:** `terraform fmt`, `terraform validate`, and `terraform plan` are **`$0.00`** (read-only). Do **NOT** run `terraform apply` unless you intentionally want to spin up AWS resources (and always run `terraform destroy` immediately after testing!).
