# Terraform CodePipeline V2, CodeBuild, AWS Budgets & Outputs Q&A

**Provider:** Terraform (`hashicorp/aws`) + `AWS CodePipeline` / `CodeBuild` / `SNS` / `AWS Budgets`  
**Topic:** `aws_budgets_budget` `depends_on` SNS Policy (`SourceAccount`/`SourceArn`), Scoping CodeBuild `StartInstanceRefresh` Dynamically to ASG ARNs, CodePipeline `V2` `QUEUED` Mode, and `outputs.tf`

---

## Q1: Why does `aws_budgets_budget` require `depends_on = [aws_sns_topic_policy.billing_alerts]` with `aws:SourceAccount`/`aws:SourceArn` conditions, how does `ci-cd-budget.tf` scope CodeBuild `StartInstanceRefresh` dynamically to ASG ARNs, and what makes `outputs.tf` essential after `terraform apply`?

### Short Summary

Inside [`ci-cd-budget.tf`](file:///mnt/D/acoscale-company/voiceseek/infra/ci-cd-budget.tf#L204-L250), **AWS Budgets immediately validates publish access to your SNS topic when creating the budget**. Because `aws_sns_topic_policy.billing_alerts` is a separate Terraform resource (whose `arn` reference points to `aws_sns_topic.billing_alerts.arn`, not the policy itself!), omitting **`depends_on = [aws_sns_topic_policy.billing_alerts]`** lets Terraform create the budget *before* `budgets.amazonaws.com` gets `SNS:Publish` permission — causing `AccessDenied` at apply time!

Meanwhile, `ci-cd-budget.tf` builds an **IAM least-privilege policy dynamically** using `[for asg in aws_autoscaling_group.tiers : asg.arn]` so `voiceseek-prod-deploy` can trigger rolling refreshes **only** on VoiceSeek's 3 ASGs, while [`outputs.tf`](file:///mnt/D/acoscale-company/voiceseek/infra/outputs.tf) prints generated values (like `public_alb_dns_name` for Namecheap CNAMEs) cleanly without digging through AWS Console tabs.

---

### Detailed Explanation

#### 1. Easy Mental Model: Checking the Mailbox Key Before Mailing + Dynamic Name Badges

* **`depends_on = [aws_sns_topic_policy.billing_alerts]` = Putting the Gate Key in Place Before the Inspector Arrives:**
  * Imagine AWS Budgets knocks on the SNS Topic door the exact millisecond `aws_budgets_budget.monthly` is created. If Terraform ran `aws_budgets_budget` and `aws_sns_topic_policy` in parallel and `aws_budgets_budget` arrived 1 second early, SNS slams the door shut! `depends_on` forces Terraform to finish attaching the `budgets.amazonaws.com` policy first.
* **`[for asg in aws_autoscaling_group.tiers : asg.arn]` = Dynamic Permission List:**
  * ASG ARNs include a random AWS-generated UUID (`autoScalingGroup:a2cb3fb4-...:autoScalingGroupName/voiceseek-dialer-asg`) that doesn't exist until AWS creates the ASG! Writing `for` over `aws_autoscaling_group.tiers` lets Terraform inject the exact 3 UUID ARNs automatically after `T6` creates them.
* **`outputs.tf` = Your Final Deployment Receipt:**
  * Every time AWS generates dynamic endpoints (`public_alb_dns_name`, `rds_endpoint`, `valkey_primary_endpoint`), `outputs.tf` prints them straight in your terminal (and lets `terraform output -raw public_alb_dns_name` feed scripts/DNS pipelines!).

---

#### 2. How `ci-cd-budget.tf` & `outputs.tf` Work Under the Hood

1. **Least-Privilege CodeBuild Policy (`data.aws_iam_policy_document.codebuild`):**
   * Grants `logs:*` scoped strictly to `/aws/codebuild/voiceseek-*`, S3/KMS access strictly to `deploy_artifacts` + `aws_kms_key.main`, `autoscaling:StartInstanceRefresh` scoped to the exact 3 ASG ARNs, and `*` **only** on read-only `DescribeInstanceRefreshes` / `DescribeAutoScalingGroups` (because AWS does not support resource-level ARN filtering on `Describe*`).
2. **CodeBuild `ARM_CONTAINER` + `for_each` (`build` + `deploy`):**
   * Both projects share `aws/codebuild/amazonlinux-aarch64-standard:3.0` (`BUILD_GENERAL1_SMALL`), differing only in `buildspec` (`buildspec.yml` vs `deploy/ec2/buildspec-deploy.yml`) and `ARTIFACT_BUCKET`.
3. **CodePipeline `V2` (`pipeline_type = "V2"`, `execution_mode = "QUEUED"`):**
   * Connects GitHub `acoscale/voiceseek` (`main`) via `CodeStarSourceConnection` (`var.github_connection_arn`), uses your KMS-encrypted `deploy_artifacts` bucket as `artifact_store` (zero stray auto-buckets), and chains `Source → Build → Deploy`.
4. **Confused-Deputy Protection on SNS (`aws:SourceAccount` + `aws:SourceArn`):**
   * Restricts `budgets.amazonaws.com` so **only** budgets inside your AWS account (`043699392309`) can publish alerts into `voiceseek-billing-alerts`.

---

#### 3. Explaining Everything We Configured (`ci-cd-budget.tf` & `outputs.tf`)

| Resource / Pattern | Exact Configuration | Why We Chose It |
|---|---|---|
| **`aws_codebuild_project.pipeline`** | `ARM_CONTAINER`, `amazonlinux-aarch64-standard:3.0`, `for_each` (`build` & `deploy`) | Compiles native ARM64 binaries for `t4g` EC2s and runs `buildspec-deploy.yml` with zero Docker/Packer changes. |
| **`aws_codepipeline.main`** | `V2`, `QUEUED`, 3 stages, `deploy_artifacts` + CMK `artifact_store` | Matches modern AWS Console V2 pipelines; queues concurrent commits cleanly instead of failing. |
| **`aws_sns_topic_policy.billing_alerts`** | Allows `budgets.amazonaws.com` with `SourceAccount` & `SourceArn` | Required so AWS Budgets can deliver alerts; blocks cross-account confused-deputy spoofing. |
| **`aws_budgets_budget.monthly`** | `dynamic "notification"` (`50%` Actual, `80%` Actual, `100%` Forecasted), `depends_on` policy | `$0.00` (first 2 AWS Budgets free); `depends_on` prevents SNS race errors on initial `apply`. |
| **`outputs.tf`** | Exposes `public_alb_dns_name`, `rds_endpoint`, `valkey_primary_endpoint`, `asg_names`, etc. | Eliminates manual AWS Console hunting after `terraform apply`. |

---

#### 4. How CI/CD Pipelines & Outputs Are Used in Real-World Production

1. **`terraform output -json` for Downstream Automation:**
   * Real teams read `terraform output -raw public_alb_dns_name` directly inside Route53 / Cloudflare Terraform stacks or smoke-test scripts (`curl -f https://$(terraform output -raw ...)`).
2. **CodeConnections External Auth Trap (`PENDING` vs `AVAILABLE`):**
   * Because GitHub App OAuth installation requires clicking **"Authorize"** once in a browser, teams never create active CodeConnections from scratch inside Terraform — instead, they create & authorize `voiceseek-github-conn` once and pass its ARN (`var.github_connection_arn`) into Terraform!
3. **Never Output Secrets Without `sensitive = true`:**
   * Anything printed in `outputs.tf` shows up in plain text at the end of `terraform apply` and inside CI logs — only output non-secret endpoints, ARNs, and bucket names (or add `sensitive = true` if ever exposing sensitive values).

---

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — Missing `depends_on` Between `aws_budgets_budget` and `aws_sns_topic_policy`:**
  * `aws_budgets_budget` references `aws_sns_topic.billing_alerts.arn`, NOT `aws_sns_topic_policy.billing_alerts` — Terraform has no implicit edge to the policy unless you declare **`depends_on = [aws_sns_topic_policy.billing_alerts]`**.
* **Gotcha 2 — Confirming SNS Email Subscriptions Out-of-Band:**
  * Terraform creates `aws_sns_topic_subscription` in `PendingConfirmation` state and **cannot** click the confirmation email in your Gmail inbox for you (`terraform destroy` also ignores unconfirmed subscriptions safely). Always click `Confirm subscription` in email right after `apply`!
* **Gotcha 3 — `autoscaling:Describe*` Rejecting Resource ARNs:**
  * Trying to scope `autoscaling:DescribeInstanceRefreshes` to an ASG ARN fails AWS IAM evaluation (`AccessDenied`) — AWS requires `Resource = "*"` on `Describe*` actions while `StartInstanceRefresh` stays tightly scoped to your 3 ASG ARNs.
