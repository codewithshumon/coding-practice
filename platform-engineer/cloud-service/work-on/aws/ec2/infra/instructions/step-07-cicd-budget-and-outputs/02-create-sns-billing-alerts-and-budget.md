# Step 7 — Mini-Step 7.2: Create SNS Billing Alerts & AWS Monthly Budget (`ci-cd-budget.tf`)

**Folder:** `instructions/step-07-cicd-budget-and-outputs/`  
**Target File:** [`../../ci-cd-budget.tf`](../../ci-cd-budget.tf) (`L17-L21`, `L204-L263`)  
**Cost:** `$0.00` (First 2 AWS Budgets + SNS Free Tier are completely free)  
**Previous:** [`01-create-codebuild-and-codepipeline-v2.md`](./01-create-codebuild-and-codepipeline-v2.md)  
**Next:** [`03-define-outputs-and-final-validate.md`](./03-define-outputs-and-final-validate.md)

---

## 1. What You Need to Do

1. Create `aws_sns_topic.billing_alerts` (`Standard`, encryption disabled `$0.00`).
2. Attach `aws_sns_topic_policy.billing_alerts` allowing `budgets.amazonaws.com` `SNS:Publish` with `aws:SourceAccount` and `aws:SourceArn` conditions.
3. Add `aws_sns_topic_subscription.billing_email` (`var.alert_email`) and `aws_budgets_budget.monthly` (`Monthly`, `COST`, `var.monthly_budget_limit_usd`) with `dynamic "notification"` (`50%` Actual, `80%` Actual, `100%` Forecasted) and **`depends_on = [aws_sns_topic_policy.billing_alerts]`**.

---

## 2. Why We Are Doing It

* **`depends_on` SNS Policy:** AWS Budgets checks publish permissions immediately when created; without explicit `depends_on`, Terraform can race and fail with `AccessDenied`.
* **`100%` `FORECASTED` Alert:** Warns you days before month-end if daily NAT/ALB/EC2 spend will cross your cap, even when actual spend is still low.

---

## 3. What Will Happen After Doing It

* Permanent 24/7 FinOps cost protection is provisioned (`$0.00`); clicking `Confirm subscription` in Gmail activates email alerts (`push-aws/step-04/`).
