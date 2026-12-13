# Step 7 — Mini-Step 7.1: Create CodeBuild Projects & CodePipeline V2 (`ci-cd-budget.tf`)

**Folder:** `instructions/step-07-cicd-budget-and-outputs/`  
**Target File:** [`../../ci-cd-budget.tf`](../../ci-cd-budget.tf) (`L1-L202`)  
**Cost:** CodeBuild 100 free min/mo + CodePipeline V2 100 free action min/mo  
**Previous:** [`../step-06-alb-launch-templates-and-asg/03-create-launch-templates-and-asgs.md`](../step-06-alb-launch-templates-and-asg/03-create-launch-templates-and-asgs.md)  
**Next:** [`02-create-sns-billing-alerts-and-budget.md`](./02-create-sns-billing-alerts-and-budget.md)

---

## 1. What You Need to Do

1. Create `aws_iam_role.codebuild` + inline policy scoping `logs:*`, S3/KMS `deploy_artifacts`, and `autoscaling:StartInstanceRefresh` strictly to `[for asg in aws_autoscaling_group.tiers : asg.arn]`.
2. Create `aws_codebuild_project.pipeline` (`for_each` for `build` using `buildspec.yml` and `deploy` using `deploy/ec2/buildspec-deploy.yml`) on `ARM_CONTAINER` (`aws/codebuild/amazonlinux-aarch64-standard:3.0`).
3. Create `aws_iam_role.codepipeline` + `aws_codepipeline.main` (`V2`, `QUEUED`, `Source` via `CodeStarSourceConnection` → `Build` → `Deploy`, using `deploy_artifacts` + CMK as `artifact_store`).

---

## 2. Why We Are Doing It

* **Native ARM64 Compilation (`ARM_CONTAINER`):** Builds Go, `@prisma/client`, `bcrypt`, and Next.js SWC natively for `t4g.micro` Graviton CPUs.
* **Custom `artifact_store` + `QUEUED` Mode:** Avoids creating a stray extra S3 bucket and queues overlapping commits cleanly without breaking in-flight ASG refreshes.

---

## 3. What Will Happen After Doing It

* Every `git push origin main` triggers `Source → Build → Deploy`, compiling all 3 apps and executing zero-downtime `StartInstanceRefresh` sequentially across Dialer, Backend, and Frontend ASGs.
