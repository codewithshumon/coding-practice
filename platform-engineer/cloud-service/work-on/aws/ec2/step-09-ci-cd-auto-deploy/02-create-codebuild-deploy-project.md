# Mini-Step 9.2b: Create CodeBuild Deploy Project (`voiceseek-prod-deploy`)

**Step:** Step 9 — Zero-Downtime CD Auto-Deploy (`step-09-ci-cd-auto-deploy`)  
**Mini-Step:** `9.2b`  
**Previous:** [01-add-asg-refresh-iam-policy.md](./01-add-asg-refresh-iam-policy.md)  
**Next:** `03-add-deploy-stage-to-codepipeline.md`

---

## Cost Preview (Metered Resource)
- **AWS CodeBuild (`voiceseek-prod-deploy`):** `$0.00/mo` idle (pay per build minute only; `100` free build minutes/mo in Free Tier, then `~$0.0034/min` on ARM64 `2 vCPUs, 4 GiB`).

---

## Where to Go in the AWS Console
1. Search **`CodeBuild`** (`Alt+S`) → **Build projects** → **Create build project**.

---

## Quick Reference Table (`Create build project` — `voiceseek-prod-deploy`)

| Section | Exact Console Field Name | Value to Put |
|---|---|---|
| **Project configuration** | **Project name** | `voiceseek-prod-deploy` |
| **Source** | **Source provider** | **GitHub** (Repository in my GitHub account, or via CodeConnections `voiceseek-github-conn` — same as `voiceseek-prod-build`; Note: when invoked by CodePipeline Stage 3, CodePipeline overrides Source with `SourceArtifact`) |
| **Source** | **Repository** | `https://github.com/acoscale/voiceseek.git` *(Branch: `main`)* |
| **Source** | **Webhook** | **Unchecked** *(CodePipeline triggers this project automatically!)* |
| **Environment** | **Provisioning model** | **On-demand** |
| **Environment** | **Environment image** | **Managed image** |
| **Environment** | **Compute** | **EC2** |
| **Environment** | **Operating system** | **Amazon Linux** |
| **Environment** | **Runtime(s)** | **Standard** |
| **Environment** | **Image** | **`aws/codebuild/amazonlinux-aarch64-standard:3.0`** |
| **Environment** | **Compute (`vCPUs/Memory`)** | **`2 vCPUs, 4 GiB`** (smallest/cheapest ARM64 option) |
| **Environment** | **Service role** | **Existing service role** → **`voiceseek-codebuild-role`** |
| **Buildspec** | **Build specifications** | **Use a buildspec file** |
| **Buildspec** | **Buildspec name** | `deploy/ec2/buildspec-deploy.yml` |
| **Artifacts** | **Type** | **No artifacts** |
| **Logs** | **CloudWatch logs** | Checked *(auto-creates `/aws/codebuild/voiceseek-prod-deploy`)* |

2. Click **Create build project**.
