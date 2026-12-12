# AWS ASG Instance Refresh & Zero-Downtime Stage 3 CI/CD Q&A

**Provider:** AWS (`us-east-2` / Ohio)  
**Topic:** CodePipeline Stage 3 (`voiceseek-prod-deploy`), Auto Scaling `StartInstanceRefresh`, Rolling Zero-Downtime Parameters (`MinHealthyPercentage=100`, `MaxHealthyPercentage=200`), CodeDeploy Comparison, and IAM/CodeBuild/Bash Fixes

---

## Q1: What is AWS Auto Scaling Instance Refresh (`StartInstanceRefresh`), how does CodePipeline Stage 3 (`voiceseek-prod-deploy`) achieve zero-downtime deploys vs AWS CodeDeploy, why did we refresh `dialer → backend → frontend` sequentially with `MinHealthyPercentage=100` / `MaxHealthyPercentage=200`, and what real IAM/CodeBuild/Bash errors did we fix?

### Short Summary

**ASG Instance Refresh (`StartInstanceRefresh`)** is AWS Auto Scaling's built-in **immutable rolling replacement** mechanism: instead of mutating or patching live servers in place, it launches brand-new EC2 instances from your Launch Template (pulling the latest `<tier>/bundle.tar.gz` from S3), waits until the ALB Target Group confirms they are **`Healthy`**, and *only then* drains (`30s`) and terminates the old instances.

In **Step 9.2**, we added **Stage 3 (`Deploy` → `voiceseek-prod-deploy`)** to `voiceseek-prod-pipeline` using [buildspec-deploy.yml](file:///mnt/D/acoscale-company/voiceseek/deploy/ec2/buildspec-deploy.yml) so every `git push origin main` automatically builds S3 artifacts and rolls `voiceseek-dialer-asg → voiceseek-backend-asg → voiceseek-frontend-asg` sequentially with **zero downtime** (`MinHealthyPercentage=100`, `MaxHealthyPercentage=200`, `InstanceWarmup=120`).

---

### Detailed Explanation

#### 1. Easy Mental Model: Swapping Delivery Trucks on the Highway

* **In-Place Deploy (`git pull` / CodeDeploy In-Place on 1 server):** Stopping the truck on the side of the road, popping the hood, and swapping the engine while customers wait — if anything goes wrong mid-install, traffic drops (`502`).
* **ASG Instance Refresh (`MinHealthyPercentage=100`, `MaxHealthyPercentage=200`):**
  1. Keep your old truck (`100%`) driving and serving customers.
  2. Put a brand-new truck (`200%` max temporary capacity) on the highway beside it, fill it with the latest cargo (`s3://.../bundle.tar.gz`), and verify it passes the safety check (`ELB Healthy`).
  3. **Only after the new truck is `Healthy`**, smoothly divert new customers to it, let the old truck finish its current deliveries (`30s` Deregistration Delay), and retire the old truck!

---

#### 2. How Stage 3 (`voiceseek-prod-deploy`) Works Under the Hood

1. **Why Sequential (`dialer → backend → frontend`) Instead of All 3 at Once:**
   * Currently we have **3 `t4g.micro`** instances running (`6` vCPUs total).
   * Launching `+1` replacement per tier **one at a time** needs only **+1 extra `t4g.micro`** (`8` vCPUs peak) — avoiding AWS new-account EC2 vCPU quota limits (`VcpuLimitExceeded`) and guaranteeing `dialer` refreshes first, then `backend`, then `frontend`.
2. **Why `MinHealthyPercentage=100` AND `MaxHealthyPercentage=200`:**
   * If `Desired = 1` and `MaxHealthyPercentage` stayed at `100%`, ASG could **not** spin up a 2nd instance before terminating the 1st — meaning it would have to kill your only live EC2 first (**downtime!**) or refuse `MinHealthyPercentage=100`.
   * Setting `MinHealthyPercentage=100, MaxHealthyPercentage=200` allows `Desired = 1` to temporarily surge to `2` (`200%`) during rollout (fitting comfortably inside our `Max=3` ASG limit).
3. **Why We Used `Instance Refresh` (CodeBuild) Instead of AWS CodeDeploy:**
   * **AWS CodeDeploy** requires installing the `codedeploy-agent` daemon in the Golden AMI plus maintaining `appspec.yml` + lifecycle hook scripts (`BeforeInstall`, `AfterInstall`, `ApplicationStart`) — and **In-Place** mutates existing OS disks over time.
   * **Instance Refresh** uses our already-built **Packer Golden AMI + S3 `bootstrap-instance.sh`**, leaves zero mutable server drift, and auto-replaces unhealthy new deployments cleanly.

---

#### 3. Real IAM, CodeBuild & Bash Errors We Fixed Live in Step 9.2

| # | Exact Error We Hit | Root Cause | Fix Applied |
|---|---|---|---|
| **1** | `Invalid project source: source location must be a valid GitHub repository URL` | Entered `acoscale/voiceseek` instead of full HTTPS URL, and CodeBuild webhook was initially checked. | Used `https://github.com/acoscale/voiceseek` + unchecked **Primary source webhook** so only CodePipeline triggers `voiceseek-prod-deploy` *after* `Build` finishes. |
| **2** | `voiceseek-codepipeline-role is not authorized to perform: codebuild:StartBuild on project/voiceseek-prod-deploy` | Auto-created CodePipeline policy only allowed starting `voiceseek-prod-build`. | Added inline policy `voiceseek-codepipeline-deploy-codebuild` (`StartBuild`, `BatchGetBuilds`, `StopBuild`) scoped to `project/voiceseek-prod-deploy`. |
| **3** | `voiceseek-codebuild-role is not authorized to perform: autoscaling:StartInstanceRefresh` | `voiceseek-codebuild-role` originally only had S3 + KMS upload permissions. | Added `StartInstanceRefresh`, `CancelInstanceRefresh`, `DescribeInstanceRefreshes`, `DescribeAutoScalingGroups` scoped to `autoScalingGroupName/voiceseek-*`. |
| **4** | Script kept looping `Check 1/45..20/45` after `AccessDenied` | In Bash, `local refresh_id="$(failing_cmd)"` **masks the exit code** of `$(...)` because `local` itself exits `0`, bypassing `set -euo pipefail`! | Declared `local refresh_id status` on a separate line before assignment (`refresh_id="$(...)"`) and added an empty-ID guard (`fail-fast`). |

---

#### 4. How Zero-Downtime ASG Rollouts Are Used in Real-World Production

1. **Baked AMIs + `DesiredConfiguration` Rollbacks:**
   * If you pass `--desired-configuration` (e.g., new Launch Template version) to `StartInstanceRefresh` and enable **`AutoRollback`**, AWS automatically rolls traffic back to the old Launch Template version if the new instances fail ELB health checks!
2. **Baking Checkpoints & Approval Gates:**
   * Production multi-AZ fleets (`Desired >= 4`) often set `MinHealthyPercentage=75, MaxHealthyPercentage=125` with **`CheckpointPercentages`** (`50%`, `100%`) and a **Checkpoint Delay** (`10 min`) so engineers can verify CloudWatch 5xx alarms on half the fleet before replacing the rest.

---

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — Bash `local x="$(...)"` Trap Under `set -e`:**
  * Always declare `local var` separately before `var="$(cmd)"` in CI/CD scripts — otherwise `set -euo pipefail` silently ignores failing subshells!
* **Gotcha 2 — CodePipeline Stage 3 Needs `SourceArtifact`, Not `BuildArtifact`:**
  * Our `Build` stage uploads directly to S3 (`Artifacts: No artifacts`), so Stage 3's **Input artifact** must be **`SourceArtifact`** (which carries `deploy/ec2/buildspec-deploy.yml`).
