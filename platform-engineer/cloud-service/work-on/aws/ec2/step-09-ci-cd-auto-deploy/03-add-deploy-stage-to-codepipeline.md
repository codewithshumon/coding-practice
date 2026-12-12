# Mini-Step 9.2c: Add Stage 3 (`Deploy`) to `voiceseek-prod-pipeline` & Test Zero-Downtime Auto-Deploy

**Step:** Step 9 — Zero-Downtime CD Auto-Deploy (`step-09-ci-cd-auto-deploy`)  
**Mini-Step:** `9.2c`  
**Previous:** [02-create-codebuild-deploy-project.md](./02-create-codebuild-deploy-project.md)  
**Next:** `../step-10-cost-control-teardown/` (Clean Scale-Down / Delete EC2 Track before EKS)

---

## Where to Go in the AWS Console
1. In the left sidebar: **Pipeline → CodePipeline → Pipelines → `voiceseek-prod-pipeline`**.
2. Click **Edit** (top right).
3. Scroll below the **`Build`** stage and click **`+ Add stage`**.
   * **Stage name:** `Deploy` → click **Add stage**.
4. Inside the new **`Deploy`** stage, click **`+ Add action group`**:

| Exact Console Field | Value to Put |
|---|---|
| **Action name** | `ZeroDowntimeASGRefresh` |
| **Action provider** | **AWS CodeBuild** *(under Build)* |
| **Region** | **US East (Ohio)** (`us-east-2`) |
| **Input artifacts** | **`SourceArtifact`** *(contains `deploy/ec2/buildspec-deploy.yml`)* |
| **Project name** | **`voiceseek-prod-deploy`** |
| **Build type** | **Single build** |

5. Click **Done**, then click **Save** (top right of the pipeline editor) and confirm **Save**.

---

## Test Live End-to-End Auto-Deploy (`git push origin main`)
Push [buildspec-deploy.yml](/mnt/D/acoscale-company/voiceseek/deploy/ec2/buildspec-deploy.yml) to GitHub `main`:

```bash
cd /mnt/D/acoscale-company/voiceseek && git add deploy/ec2/buildspec-deploy.yml && git commit -m "ci: add zero-downtime ASG instance refresh buildspec for Stage 3" && git push origin main
```

Watch **`voiceseek-prod-pipeline`** run **Source → Build → Deploy** (`dialer-asg` → `backend-asg` → `frontend-asg`) with **`MinHealthyPercentage: 100`** (`https://voiceseek.shumon.site/health` stays `200 OK` throughout the rollout!).
