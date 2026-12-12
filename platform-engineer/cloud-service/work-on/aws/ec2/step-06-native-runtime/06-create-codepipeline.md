# Step 6 — Mini-Step 6.3d: Create AWS CodePipeline (`voiceseek-prod-pipeline`)

## Goal
Connect your GitHub repository (`acoscale/voiceseek` on `main` via `voiceseek-github-conn`) to **AWS CodeBuild (`voiceseek-prod-build`)** using **AWS CodePipeline**, so every `git push` automatically builds all 3 ARM64 artifacts (`dialer`, `backend`, `frontend`) and uploads them KMS-encrypted into `s3://voiceseek-prod-deploy-artifacts-043699392309`.

**Where to go:** Press **`Alt+S`** → type **`CodePipeline`** → open **CodePipeline (`Ohio / us-east-2`)** → click **`Create pipeline`**.

---

## Step 1: Choose Creation Option
- Select **`Build custom pipeline`** → click **`Next`**.

---

## Step 2: Pipeline Settings

| Exact Console Field Name | Value to Put | Why & Notes |
|---|---|---|
| **Pipeline name** | `voiceseek-prod-pipeline` | Matches `voiceseek-prod-*` naming convention. |
| **Execution mode** | **`Superseded`** | **Real-world production best practice:** If 2 commits land while a build is queued/running, the newer commit cancels/supersedes older queued runs instead of wasting build minutes. |
| **Service role** | **`New service role`** → `voiceseek-codepipeline-role` | Let AWS auto-create the CodePipeline role scoped to your Source, S3 Artifact Store, KMS, and CodeBuild. |
| **Advanced settings → Artifact store** | **`Custom location`** | Avoids creating a stray auto-generated `codepipeline-us-east-2-*` bucket. |
| **Bucket** | `voiceseek-prod-deploy-artifacts-043699392309` | Reuses your hardened, KMS-encrypted artifact bucket (`voiceseek-codebuild-role` already has `s3:GetObject` + `kms:Decrypt` on it!). |
| **Encryption key** | **`Customer Managed Key`** → `voiceseek-prod-kms` (`2c0f4c51-bd14-4da7-8aa7-e2cd8542cbb9`) | Enforces end-to-end CMK encryption on temporary pipeline zips too. |
| **Tags** | `Name=voiceseek-prod-pipeline`, `Environment=prod`, `Project=voiceseek`, `Tier=cicd` | Standard FinOps tags (if shown in settings/review). |

---

## Step 3: Add Source Stage

| Exact Console Field Name | Value to Put | Why & Notes |
|---|---|---|
| **Source provider** | **`GitHub (via GitHub App)`** | Uses AWS CodeConnections (never legacy GitHub v1 OAuth!). |
| **Connection** | `voiceseek-github-conn` | `arn:aws:codeconnections:us-east-2:043699392309:connection/c59a3675-249b-4e79-9e25-d07c1c5dbbbe` |
| **Repository name** | `acoscale/voiceseek` | Your VoiceSeek repo. |
| **Default branch** | `main` | Triggers production pipeline on `main`. |
| **Output artifact format** | **`CodePipeline default`** | Fast zipped source snapshot passed to CodeBuild (`buildspec.yml` needs files only, not git history). |
| **Webhook / Trigger** | **Trigger on Git push (`main`)** *(enabled by default)* | Auto-starts pipeline on every push to `main`. |

---

## Step 4: Add Build Stage

| Exact Console Field Name | Value to Put | Why & Notes |
|---|---|---|
| **Build provider** | **`AWS CodeBuild`** *(under Build provider / Other build providers)* | Runs your ARM64 Graviton build project. |
| **Region** | **`US East (Ohio)`** (`us-east-2`) | Same region as bucket & KMS key. |
| **Input artifacts** | **`SourceArtifact`** | Uses the zipped GitHub snapshot from Stage 1. |
| **Project name** | **`voiceseek-prod-build`** | Your ARM64 CodeBuild project created in `6.3c`. |
| **Build type** | **`Single build`** | Builds `dialer`, `backend`, `frontend` sequentially inside one job and uploads them to S3. |

---

## Step 5 & 6: Test Stage & Deploy Stage
- **Add test stage:** Click **`Skip test stage`** → **`Skip`**.
- **Add deploy stage:** Click **`Skip deploy stage`** → **`Skip`**.
  - *Why?* `buildspec.yml`'s `post_build` phase uploads `<tier>/bundle.tar.gz` + `<tier>/bootstrap-instance.sh` straight to your 3 S3 tier prefixes (`dialer/`, `backend/`, `frontend/`), which your **EC2 Auto Scaling Groups** download automatically via IMDSv2 on launch/refresh!

---

## Step 7: Grant KMS CMK Access to `voiceseek-codepipeline-role` & Run
When using a **Custom location** + **Customer Managed Key (`voiceseek-prod-kms`)**, AWS CodePipeline's auto-generated `voiceseek-codepipeline-role` does **not** include `kms:GenerateDataKey` by default.

1. Open **IAM → Roles → `voiceseek-codepipeline-role`** → **Add permissions → Create inline policy → JSON**:
```json
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid": "UseVoiceSeekKmsForPipelineArtifacts",
            "Effect": "Allow",
            "Action": [
                "kms:GenerateDataKey",
                "kms:GenerateDataKeyWithoutPlaintext",
                "kms:Decrypt",
                "kms:Encrypt",
                "kms:ReEncrypt*",
                "kms:DescribeKey"
            ],
            "Resource": "arn:aws:kms:us-east-2:043699392309:key/2c0f4c51-bd14-4da7-8aa7-e2cd8542cbb9"
        }
    ]
}
```
2. Save as **`voiceseek-codepipeline-kms-access`**.
3. Return to **`voiceseek-prod-pipeline`** and click **`Rerun`** / **`Release change`** (`Source` → `Build`).
4. Once **`Build`** shows **Succeeded (green)**, check **`s3://voiceseek-prod-deploy-artifacts-043699392309/`** to confirm `dialer/`, `backend/`, and `frontend/` each contain `bundle.tar.gz` and `bootstrap-instance.sh` encrypted with `voiceseek-prod-kms`.
