# AWS CodePipeline V2, CodeBuild (`buildspec.yml`) & CodeConnections Q&A

**Provider:** AWS (`us-east-2` / Ohio)  
**Topic:** AWS-Native CI/CD (`voiceseek-github-conn`, `voiceseek-prod-build`, `voiceseek-prod-pipeline`), ARM64 Native Compilation, and KMS-Encrypted S3 Release Artifacts

---

## Q1: How do AWS CodeConnections, CodeBuild (`buildspec.yml`), and CodePipeline V2 work together in VoiceSeek, explain every choice we made, how can I easily understand it, and how is it used in real-world production?

### Short Summary

Instead of running external Jenkins servers or compiling production code on a developer laptop, we built a **100% serverless AWS-native CI/CD pipeline**:
1. **AWS CodeConnections (`voiceseek-github-conn`):** Securely links GitHub (`acoscale/voiceseek` on `main`) to AWS via a least-privilege GitHub App installation (`$0.00`).
2. **AWS CodePipeline V2 (`voiceseek-prod-pipeline`):** Watches `main` for new commits, automatically cancels older queued runs (`Superseded`), stores source artifacts KMS-encrypted in S3, and triggers CodeBuild.
3. **AWS CodeBuild (`voiceseek-prod-build`):** Spins up an ephemeral **ARM64 (`aarch64`) Linux VM** matching our `t4g.micro` EC2 CPUs, runs `buildspec.yml` to compile Go Dialer + NestJS Backend + Next.js Frontend, and uploads 3 KMS-encrypted `bundle.tar.gz` releases to `s3://voiceseek-prod-deploy-artifacts-043699392309`.

---

### Detailed Explanation

#### 1. Easy Mental Model: The Automated Factory Conveyor Belt

* **GitHub (`acoscale/voiceseek`):** The master recipe book. Whenever you `git push origin main`, you update the recipe.
* **CodeConnections (`voiceseek-github-conn`):** The **locked courier pass** giving AWS permission to read *only* the `acoscale/voiceseek` repository (NOT your whole GitHub org!).
* **CodePipeline V2 (`voiceseek-prod-pipeline`):** The **factory conveyor belt supervisor**:
  * Stage 1 (**Source**): Pulls the exact commit (`0bc9f48c`), zips it KMS-encrypted into S3, and passes it to Stage 2.
  * Stage 2 (**Build**): Hands the zip to CodeBuild.
* **CodeBuild (`voiceseek-prod-build`):** A **self-destructing clean-room assembly workshop**:
  * Spins up a fresh ARM64 machine (`2 vCPUs, 4 GiB`), compiles all 3 tiers cleanly from scratch, encrypts the outputs with `voiceseek-prod-kms`, places `<tier>/bundle.tar.gz` + `<tier>/bootstrap-instance.sh` on the S3 shipping shelf, and **destroys itself** (you pay only per build minute!).

---

#### 2. Explaining Every Choice & IAM Policy We Configured

##### A. CodeConnections (`acoscale` GitHub Organization)
* **Why CodeConnections Instead of Classic Personal Access Tokens (PAT):** PATs break when an employee leaves and often have broad account scope. CodeConnections uses a short-lived **GitHub App installation** restricted solely to `acoscale/voiceseek`, reversible in 1 click from GitHub Organization Settings.

##### B. CodeBuild (`voiceseek-prod-build`)
* **Image (`aws/codebuild/amazonlinux-aarch64-standard:3.0`, `EC2 2 vCPUs, 4 GiB`):** Matches our `t4g.micro` ARM64 runtime! Compiles native `bcrypt` bindings and `GOARCH=arm64` Go binaries without any QEMU emulation overhead.
* **Artifacts (`No artifacts` in project config, `post_build` `aws s3 cp` in `buildspec.yml`):**
  * Why? Instead of CodeBuild dumping 1 messy unencrypted zip, `buildspec.yml` explicitly builds **3 isolated tarballs** (`dialer/bundle.tar.gz`, `backend/bundle.tar.gz`, `frontend/bundle.tar.gz`) + `bootstrap-instance.sh` using `--sse aws:kms --sse-kms-key-id ...`.
* **IAM Policy (`voiceseek-codebuild-s3-kms-write` on `voiceseek-codebuild-role`):**
  * Grants `s3:PutObject` / `GetObject` on `voiceseek-prod-deploy-artifacts-043699392309/*` and `kms:GenerateDataKey` / `Decrypt` on `voiceseek-prod-kms`.

##### C. CodePipeline V2 (`voiceseek-prod-pipeline`)
* **Execution Mode (`Superseded`):** If you push 3 quick bugfix commits back-to-back, `Superseded` lets the newest commit overtake older queued runs instead of wasting build minutes on stale commits.
* **Artifact Store (`Custom location` + `voiceseek-prod-kms`):** Stores pipeline handoff zips inside our existing KMS-encrypted bucket instead of creating an extra unencrypted AWS-managed default bucket!
* **IAM Policy (`voiceseek-codepipeline-kms-access`):** Needed so CodePipeline's own role can encrypt/decrypt artifacts in `voiceseek-prod-deploy-artifacts-043699392309` using `voiceseek-prod-kms`.

---

#### 3. How AWS CI/CD Is Used in Real-World Production

1. **Stage 3 Deploy Action (`CodeDeploy` or `ASG Instance Refresh`):**
   * Right now Stage 1–2 update S3 (`Succeeded`), and EC2s pull S3 at boot. In full zero-touch CD, teams add a Stage 3 deploy action that triggers **CodeDeploy In-Place/Blue-Green** or an **ASG `StartInstanceRefresh`** (`MinHealthyPercentage = 100%`) so pushing to `main` rolls out new EC2s automatically without clicking the console.
2. **Build-Time vs. Runtime Env Vars (`NEXT_PUBLIC_*` Gotcha):**
   * Look at lines 9–11 of `buildspec.yml`: `NEXT_PUBLIC_API_URL`, `NEXT_PUBLIC_APP_URL`, `NEXT_PUBLIC_WS_URL` are baked into Next.js client JavaScript **at CodeBuild compile time**, whereas Backend/Dialer secrets (`DATABASE_URL`, JWT) are fetched **at EC2 boot time** into RAM (`tmpfs`)!
3. **Separate Staging vs. Production Pipelines:**
   * Real teams deploy `develop` → Staging ASGs automatically, run integration/smoke tests, and add a **Manual Approval** gate in CodePipeline before promoting the exact tested build artifact to Production ASGs.

---

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — CodeBuild Cache & Clean Installs:**
  * CodeBuild uses `--frozen-lockfile` (`pnpm install --frozen-lockfile`), so `pnpm-lock.yaml` must stay in sync with `package.json` or the build fails early (which protects prod from surprise dependency upgrades!).
* **Gotcha 2 — Customer-Managed KMS Requires Explicit CI/CD Policies:**
  * Using a custom KMS key (`voiceseek-prod-kms`) on your S3 deploy bucket means **both** `voiceseek-codepipeline-role` and `voiceseek-codebuild-role` need `kms:GenerateDataKey` + `kms:Decrypt` — otherwise uploads fail with `AccessDenied`!
