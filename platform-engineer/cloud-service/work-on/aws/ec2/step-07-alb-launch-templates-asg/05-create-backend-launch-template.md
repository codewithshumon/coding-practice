# Mini-Step 7.2b: Create Backend Launch Template (`voiceseek-backend-lt`) (`$0.00` FREE)

**Step:** Step 7 — Target Groups, ALBs, Launch Templates & Tiered ASGs (`step-07-alb-launch-templates-asg`)  
**Mini-Step:** `7.2b`  
**Previous:** [04-create-frontend-launch-template.md](./04-create-frontend-launch-template.md) (`voiceseek-frontend-lt`)  
**Next:** `06-create-dialer-launch-template.md` (`voiceseek-dialer-lt`)

---

## Fast Console Shortcut (`Source template`)
Instead of filling every dropdown again, click **`Create launch template`** and immediately pick **`voiceseek-frontend-lt`** under **`Source template`**! AWS pre-fills `ami-096aab03fcd2eeab9`, `t4g.micro`, no SSH key pair, `20 GiB gp3`, `IMDSv2 (V2 only, hop=1)`, and `Allow tags in metadata = Enable`.

---

## Only 6 Fields to Change (`voiceseek-frontend-lt` → `voiceseek-backend-lt`)

| Section | Exact Console Field Name | Value to Put |
|---|---|---|
| **Name & description** | **Launch template name** | `voiceseek-backend-lt` |
| **Name & description** | **Template version description** | `v1 - Backend NestJS ARM64 Golden AMI + IMDSv2 + tmpfs secrets` |
| **Source template** | **Launch template name** | **`voiceseek-frontend-lt`** *(Version `1`)* |
| **Network settings** | **Security groups** | Remove `voiceseek-frontend-sg` (`×`) → select **`sg-059f3405bc4294f68` (`voiceseek-backend-sg`)** |
| **Resource tags** | **Update 3 of the 5 inherited tags** | 1. `Name` = **`voiceseek-backend-ec2`**<br>2. **`Role`** = **`backend`** *(CRITICAL for `fetch-secrets.sh`!)*<br>3. `Tier` = **`backend`**<br>*(Keep `Environment=prod` & `Project=voiceseek`)* |
| **Advanced → IAM** | **IAM instance profile** | Change to **`voiceseek-backend-ec2-role`** |

### User Data (`Advanced details → User data` — replace `frontend` → `backend`)

```bash
#!/usr/bin/env bash
set -euo pipefail
aws s3 cp "s3://voiceseek-prod-deploy-artifacts-043699392309/backend/bootstrap-instance.sh" /tmp/bootstrap-instance.sh --region us-east-2
chmod +x /tmp/bootstrap-instance.sh
/tmp/bootstrap-instance.sh backend voiceseek-prod-deploy-artifacts-043699392309 backend/bundle.tar.gz
```

*(Double-check `Metadata version = V2 only (token required)` & `Allow tags in metadata = Enable` remained inherited before clicking **`Create launch template`**!)*
