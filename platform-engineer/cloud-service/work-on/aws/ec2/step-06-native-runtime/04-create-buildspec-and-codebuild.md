# Step 6 — Mini-Step 6.3b & 6.3c: Add `buildspec.yml`, Push to GitHub & Create AWS CodeBuild Project

## Goal
1. **`6.3b`:** Add `buildspec.yml` at the root of `voiceseek` and push `deploy/ec2/` + `buildspec.yml` cleanly to `acoscale/voiceseek` so AWS CodeBuild has your build instructions.
2. **`6.3c`:** Create the **AWS CodeBuild (`voiceseek-prod-build`)** ARM64 project yourself in the AWS Console, scoped with least-privilege S3 & KMS permissions.

---

## Sub-Step 6.3b — Verify Git Changes & Push to GitHub

1. Confirm `buildspec.yml` is at the repo root (`/mnt/D/acoscale-company/voiceseek/buildspec.yml`).
2. Verify `voiceseek-github-conn` ARN is **`arn:aws:codeconnections:us-east-2:043699392309:connection/c59a3675-249b-4e79-9e25-d07c1c5dbbbe`** (`Available`).
3. Commit & push **`buildspec.yml`** + **`deploy/ec2/`** + **`.gitignore`** (never `node_modules/` or `deploy/ec2/dist/`!) to GitHub so CodePipeline/CodeBuild can pull them.

---

## Sub-Step 6.3c — Create AWS CodeBuild Project (`voiceseek-prod-build`)

**Where to go:** Press **`Alt+S`** → type **`CodeBuild`** → open **CodeBuild** (`Ohio / us-east-2`) → click **`Create project`**.

| Section | Exact Console Field Name | Value to Put | Why & Notes |
|---|---|---|---|
| **Project configuration** | **Project name** | `voiceseek-prod-build` | Matches `voiceseek-prod-*` convention. |
| **Source** | **Source provider** | **`GitHub`** | Connects via your `voiceseek-github-conn` CodeConnection. |
| **Source** | **Credential / Connection** | **`voiceseek-github-conn`** | Uses the GitHub App installation scoped strictly to `acoscale/voiceseek`. |
| **Source** | **Repository** | `acoscale/voiceseek` | Your target repo (`main` or your chosen branch). |
| **Environment** | **Provisioning model** | **`On-demand`** | Pay only per build minute (`100` min/mo Free Tier). |
| **Environment** | **Environment image** | **`Managed image`** | AWS-maintained image (`No container upkeep`). |
| **Environment** | **Compute** | **`EC2`** | Standard CodeBuild compute. |
| **Environment** | **Operating system** | **`Amazon Linux`** | Uses **`amazonlinux-aarch64-standard:3.0`** for native ARM64! |
| **Environment** | **Architecture / Image** | **ARM (`aarch64`)** → `aws/codebuild/amazonlinux-aarch64-standard:3.0` | **CRITICAL:** Compiles `bcrypt`, `@prisma/client`, Next.js SWC, and Go **natively for ARM64 (`t4g`)**! *(If AWS Free Plan doesn't list ARM64 under `Small`, check `Compute` options on screen before creating.)* |
| **Environment** | **Service role** | **`New service role`** → `voiceseek-codebuild-role` | Automatically gets CloudWatch Logs + S3 artifact permissions (we'll attach inline KMS + S3 write policy on `voiceseek-codebuild-role` right after!). |
| **Buildspec** | **Build specifications** | **`Use a buildspec file`** (`buildspec.yml`) | Reads `/buildspec.yml` from your repo root. |
| **Artifacts** | **Type** | **`No artifacts`** | Why? `buildspec.yml`'s `post_build` phase uploads directly into your 3 tier prefixes (`dialer/bundle.tar.gz`, `backend/bundle.tar.gz`, `frontend/bundle.tar.gz`) encrypted with `voiceseek-prod-kms`! |
| **Logs** | **CloudWatch logs** | **Checked** (`Group: /aws/codebuild/voiceseek-prod-build`) | Lets you watch live build output in AWS Console. |
| **Tags** | **4 FinOps Tags** | `Name=voiceseek-prod-build`, `Environment=prod`, `Project=voiceseek`, `Tier=cicd` | Standard tracking. |

> [!IMPORTANT]
> **KMS + S3 Bucket Permission on `voiceseek-codebuild-role`:**
> Right after creating `voiceseek-prod-build`, we'll add an inline policy to `voiceseek-codebuild-role` granting `s3:PutObject` on `arn:aws:s3:::voiceseek-prod-deploy-artifacts-043699392309/*` + `kms:GenerateDataKey*` / `kms:Decrypt` on `voiceseek-prod-kms` (`2c0f4c51-...`) so CodeBuild can upload KMS-encrypted bundles!
