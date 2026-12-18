# AWS CodeBuild Log Debugging & KMS Key ARN Scoping Q&A

**Services:** AWS CodePipeline V2, AWS CodeBuild, Amazon CloudWatch Logs, AWS KMS, Amazon S3  
**Topic:** CLI Debugging (`list-builds-for-project` → `batch-get-builds` → `logs get-log-events`), Why Stale Key ARNs Cause `AccessDenied` on `kms:GenerateDataKey`, and Dynamic vs. Hardcoded KMS References in `buildspec.yml`

---

## Q1: How do you find the exact root cause of a failed CodePipeline `Build` stage in seconds from the CLI?

### Short Summary

When CodePipeline reports `Build: Failed`, you don't need to click through nested AWS Console tabs — **three chained AWS CLI calls** take you straight from the CodeBuild project name (`voiceseek-prod-build`) to the exact failed phase and the last 40 CloudWatch log lines where `exit status 1` happened.

---

### Detailed Explanation

#### 1. Easy Mental Model: Follow the Flight Recorder Link (`Project → Build ID → Log Stream`)

1. **`aws codebuild list-builds-for-project`** gives the newest build ID (`ids[0]`).
2. **`aws codebuild batch-get-builds`** tells you *which phase* failed (`POST_BUILD` vs `BUILD` vs `INSTALL`) AND returns the exact CloudWatch `logs.streamName`.
3. **`aws logs get-log-events`** prints the trailing CloudWatch log lines from `/aws/codebuild/voiceseek-prod-build` right inside your terminal!

#### 2. Explaining Every Line We Ran

| Command | Input | What It Returns |
|---|---|---|
| `aws codebuild list-builds-for-project --project-name voiceseek-prod-build --query 'ids[0]'` | CodeBuild project name | Latest build execution ID (`voiceseek-prod-build:uuid`). |
| `aws codebuild batch-get-builds --ids "$BUILD_ID" --query 'builds[0].phases[?phaseStatus==\`FAILED\`]'` | Build ID | Exact failed phase (`POST_BUILD`) and error context message. |
| `aws logs get-log-events --log-group-name /aws/codebuild/voiceseek-prod-build --log-stream-name "$STREAM" --limit 40` | Log group + stream name | Bottom 40 lines showing `AccessDenied` on `kms:GenerateDataKey`. |

#### 3. How It Is Used in Real-World Production

* **Faster Incident Triage & AI/ChatOps Integrations:** On-call SREs and Slack/GitHub CI bots pull `batch-get-builds` + `logs get-log-events` automatically to post failing build errors straight into Pull Requests instead of forcing devs to open the AWS Console.

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — Confusing `UPLOAD_ARTIFACTS` Failure with `POST_BUILD`:** Look at each phase's `phaseStatus`: compilation (`BUILD`) may have completely succeeded (`SUCCEEDED`), while only `POST_BUILD` (`S3` upload) failed!

---

## Q2: Why did `aws s3 cp --sse aws:kms` fail with `AccessDenied` on `kms:GenerateDataKey` even though `ci-cd-budget.tf` granted `kms:GenerateDataKey*`?

### Short Summary

Terraform's `ci-cd-budget.tf` scoped **`voiceseek-codebuild-role`** strictly (least privilege!) to **`aws_kms_key.main.arn`** (`key/5e5dc8cb-...`). However, line 8 of **`buildspec.yml`** still contained your **old Step-10 pending-deletion KMS Key ARN (`key/2c0f4c51-...`)**! So CodeBuild asked KMS to generate a data key using an old key ARN that `voiceseek-codebuild-role` had zero permission on — and AWS KMS correctly denied it!

---

### Detailed Explanation

#### 1. Easy Mental Model: Locking the New Vault While Mailing Packages to the Old Vault's Serial Number

* When Terraform recreated the KMS CMK, AWS assigned a brand-new random UUID (`5e5dc8cb-...`) and updated CodeBuild's IAM badge (`voiceseek-codebuild-role`) to unlock **only `5e5dc8cb-...`**.
* Meanwhile, `buildspec.yml` still had the old key's serial number (`2c0f4c51-...`) written inside it — so S3 tried using key `2c0f4c51-...`, which matched neither CodeBuild's IAM policy nor an active key!

#### 2. How AWS S3 SSE-KMS Authorization Works Under the Hood

1. **`aws s3 cp ... --sse aws:kms --sse-kms-key-id "$KMS_KEY_ARN"`** sends `s3:PutObject` along with header `x-amz-server-side-encryption-aws-kms-key-id`.
2. Amazon S3 calls AWS KMS **`GenerateDataKey`** on your caller's behalf using that exact KMS Key ARN.
3. AWS evaluates **both** the KMS Key Policy AND the caller's IAM Role policy (`voiceseek-codebuild-role`) for `kms:GenerateDataKey` on that Key ARN.
4. Because `resources = [aws_kms_key.main.arn]` matched `5e5dc8cb-...` while `buildspec.yml` passed `2c0f4c51-...`, IAM rejected it immediately (`AccessDenied`).

#### 3. How It Is Used in Real-World Production

* **Never Hardcode Random AWS Resource UUIDs in Application `buildspec.yml`:** KMS key UUIDs, RDS endpoints, and SG IDs change whenever stacks are rebuilt or promoted (`dev` → `staging` → `prod`). Inject dynamic ARNs via **CodeBuild Terraform `environment_variable`** blocks or resolve them via stable **`alias/...`** / SSM Parameter names!

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — KMS Explicit Resource Scoping Is Your Best Security Friend:** If `ci-cd-budget.tf` had lazily used `Resource = "*"` on KMS, CodeBuild might have failed with `KMSKeyPendingDeletion` instead — tight least-privilege scoping caught the stale ARN immediately!

---

## Q3: What is the cleanest way to avoid hardcoding KMS Key UUIDs across `buildspec.yml` and Terraform?

### Short Summary

Either **pass `KMS_KEY_ARN = aws_kms_key.main.arn` directly from Terraform's `aws_codebuild_project` environment variables** (just like `ARTIFACT_BUCKET` in `ci-cd-budget.tf`), OR reference the human-readable **KMS Alias (`alias/voiceseek-prod-kms`)**. When Terraform injects the variable at the CodeBuild project level, CodeBuild automatically overrides static defaults in `buildspec.yml` — even across full `terraform destroy` → `terraform apply` rebuilds!

---

### Detailed Explanation

#### 1. Comparing Approaches

| Approach | Survives `terraform destroy` → `apply`? | Best For |
|---|---|---|
| Hardcoded Key UUID in `buildspec.yml` | **No** (breaks when key is recreated!) | Quick one-off manual console builds only. |
| **`KMS_KEY_ARN` injected by Terraform (`ci-cd-budget.tf`)** | **Yes** (always matches `aws_kms_key.main.arn`!) | Production multi-env Terraform stacks (`dev`, `staging`, `prod`). |
| **`alias/voiceseek-prod-kms` alias** | **Yes** (stable alias re-points to new key) | Portable CLI scripts in the same AWS account. |

#### 2. How Terraform Env Vars Work with `buildspec.yml`

* In `ci-cd-budget.tf`, `environment_variable` blocks attached to `aws_codebuild_project.pipeline["build"]` (like `ARTIFACT_BUCKET`) take precedence over `env.variables` inside `buildspec.yml` — keeping infrastructure IDs owned by Terraform (`infra/`) while keeping build logic clean in `buildspec.yml`.

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — KMS Alias Constraints Cross-Account:** Within the same AWS account (`043699392309`), `alias/voiceseek-prod-kms` works for `aws s3 cp`, whereas **cross-account** S3 KMS uploads require the full KMS Key ARN (`arn:aws:kms:region:account:key/...`) or Alias ARN.
