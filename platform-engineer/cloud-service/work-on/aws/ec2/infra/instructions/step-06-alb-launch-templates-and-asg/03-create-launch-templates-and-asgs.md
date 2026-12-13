# Step 6 — Mini-Step 6.3: Create 3 Launch Templates & Auto Scaling Groups (`alb-asg.tf`)

**Folder:** `instructions/step-06-alb-launch-templates-and-asg/`  
**Target File:** [`../../alb-asg.tf`](../../alb-asg.tf) (`L169-L309`)  
**Cost:** `t4g.micro` (`~$0.0084/hr` each, Free-Tier 750h/mo eligible)  
**Previous:** [`02-create-public-alb-waf-and-https-routing.md`](./02-create-public-alb-waf-and-https-routing.md)  
**Next:** [`../step-07-cicd-budget-and-outputs/01-create-codebuild-and-codepipeline-v2.md`](../step-07-cicd-budget-and-outputs/01-create-codebuild-and-codepipeline-v2.md)

---

## 1. What You Need to Do

1. Define `aws_launch_template.tiers` (`for_each = local.asg_tiers`) with `var.golden_ami_id`, `t4g.micro`, KMS `20 GiB gp3`, `iam_instance_profile`, IMDSv2 (`http_tokens = "required"`, `hop_limit = 1`, **`instance_metadata_tags = "enabled"`**), and escaped `$${BUCKET}` User-Data running `bootstrap-instance.sh`.
2. Define `aws_autoscaling_group.tiers` (`1`–`3`, `ELB` health checks, `180s` grace, `Rolling` `instance_refresh` `100%`/`200%`, `tag { propagate_at_launch = true }`, `depends_on` DB/Redis/SSM) + `aws_autoscaling_policy.cpu` (`60%`).

---

## 2. Why We Are Doing It

* **`$${BUCKET}` Escaping:** Single `${...}` interpolates in Terraform; `$$` passes literal `${BUCKET}` to EC2 runtime Bash!
* **`instance_metadata_tags = "enabled"` + `propagate_at_launch = true`:** Stamps `Role = frontend|backend|dialer` onto instances and allows `fetch-secrets.sh` to query IMDSv2 tags without `ec2:DescribeTags`.
* **`update_default_version = true` + `"$Latest"` + `ELB` Health Checks:** Enables zero-downtime rolling upgrades and replaces crashed app servers (`502`) automatically.

---

## 3. What Will Happen After Doing It

* `voiceseek-dialer-asg`, `voiceseek-backend-asg`, and `voiceseek-frontend-asg` launch private `t4g.micro` nodes across `2a`/`2b`/`2c`, pull bundles from S3, hydrate `/run/voiceseek/*.env` in RAM, and register Healthy.
