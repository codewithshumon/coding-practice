# Step 7 — Mini-Step 7.3: Define `outputs.tf` & Run Final Validation

**Folder:** `instructions/step-07-cicd-budget-and-outputs/`  
**Target File:** [`../../outputs.tf`](../../outputs.tf)  
**Cost:** `$0.00` (offline validation only)  
**Previous:** [`02-create-sns-billing-alerts-and-budget.md`](./02-create-sns-billing-alerts-and-budget.md)  
**Next:** [`../../push-aws/README.md`](../../push-aws/README.md) (whenever ready to deploy live to AWS!)

---

## 1. What You Need to Do

1. Define `outputs.tf` exposing `vpc_id`, `public_alb_dns_name`, `internal_dialer_alb_dns_name`, `rds_endpoint`, `valkey_primary_endpoint`, `media_bucket_name`, `deploy_artifacts_bucket_name`, `codepipeline_name`, `asg_names`, and `billing_sns_topic_arn`.
2. Run final formatting and full-stack validation (`$0.00`):
   ```bash
   cd /mnt/D/acoscale-company/voiceseek/infra
   terraform fmt -check
   terraform validate
   ```

---

## 2. Why We Are Doing It

* `outputs.tf` prints AWS-generated hostnames (like `public_alb_dns_name` for Namecheap DNS and `rds_endpoint` for auditing) cleanly at the end of `terraform apply`, and supports machine-readable `terraform output -raw <name>`.
* `terraform fmt -check && terraform validate` proves all 11 `.tf` config files (`T1`–`T7`) link together cleanly with zero syntax or cross-file reference errors.

---

## 3. What Will Happen After Doing It

* `terraform fmt -check` exits `0` with no output.
* `terraform validate` prints **`Success! The configuration is valid.`**
* Your Terraform IaC blueprint is 100% ready — follow [`../../push-aws/README.md`](../../push-aws/README.md) whenever you want to spin up AWS live!
