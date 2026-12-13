# Step 5 — Mini-Step 5.1: Trigger CodePipeline Build & Zero-Downtime Deploy

**Folder:** `push-aws/step-05-build-bundles-and-init-db/`  
**Cost:** Included in `~$1.50–$2.00/day` stack (CodeBuild free tier includes 100 build min/mo; CodePipeline V2 free tier includes 100 action min/mo)  
**Previous:** [`../step-04-post-apply-secrets-and-alerts/02-populate-jwt-and-telephony-secrets.md`](../step-04-post-apply-secrets-and-alerts/02-populate-jwt-and-telephony-secrets.md)  
**Next:** [`02-run-prisma-db-push-via-ssm.md`](./02-run-prisma-db-push-via-ssm.md)

---

## 1. What You Need to Do

1. Before triggering the pipeline, make sure your latest `deploy/ec2/scripts/fetch-secrets.sh` and `deploy/ec2/buildspec-deploy.yml` changes are pushed to GitHub (`main`):
   ```bash
   cd /mnt/D/acoscale-company/voiceseek
   git status -s
   ```
   *(Commit and push any pending app/deploy updates to `main`.)*
2. Start the CodePipeline V2 execution from CLI (or click **Release change** in AWS Console → CodePipeline → `voiceseek-prod-pipeline`):
   ```bash
   aws codepipeline start-pipeline-execution \
     --name "$(cd /mnt/D/acoscale-company/voiceseek/infra && terraform output -raw codepipeline_name)" \
     --region us-east-2
   ```
3. Watch pipeline stages complete (`Source` → `Build` → `Deploy`, ~6–10 minutes):
   ```bash
   aws codepipeline get-pipeline-state \
     --name voiceseek-prod-pipeline \
     --region us-east-2 \
     --query 'stageStates[*].[stageName,latestExecution.status]' \
     --output table
   ```

---

## 2. Why We Are Doing It

* Right after `terraform apply`, the S3 bucket `voiceseek-prod-deploy-artifacts-043699392309` is **completely empty**, so the EC2 instances launched by `alb-asg.tf` have no `dialer/bundle.tar.gz`, `backend/bundle.tar.gz`, or `frontend/bundle.tar.gz` to download yet.
* Running `voiceseek-prod-pipeline` executes:
  1. **Source:** Pulls `acoscale/voiceseek` (`main`) via CodeConnections.
  2. **Build (`voiceseek-prod-build`):** Compiles Go Dialer, NestJS Backend, and Next.js Frontend on ARM64 and uploads all 3 KMS-encrypted bundles + `bootstrap-instance.sh` to S3.
  3. **Deploy (`voiceseek-prod-deploy`):** Triggers sequential `StartInstanceRefresh` on `voiceseek-dialer-asg`, `voiceseek-backend-asg`, and `voiceseek-frontend-asg` so fresh EC2s download those bundles and register **Healthy** on their Target Groups!

---

## 3. What Will Happen After Doing It

* `dialer/`, `backend/`, and `frontend/` appear inside your KMS `deploy-artifacts` S3 bucket.
* All 3 Auto Scaling Groups refresh cleanly (`Status: Successful`) and target group health checks turn **`healthy`**.
