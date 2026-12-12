# Mini-Step 7.2c: Create Dialer Launch Template (`voiceseek-dialer-lt`) (`$0.00` FREE)

**Step:** Step 7 — Target Groups, ALBs, Launch Templates & Tiered ASGs (`step-07-alb-launch-templates-asg`)  
**Mini-Step:** `7.2c`  
**Previous:** [05-create-backend-launch-template.md](./05-create-backend-launch-template.md) (`voiceseek-backend-lt`)  
**Next:** `07-create-internal-dialer-alb.md` (`voiceseek-dialer-internal-alb` + update SSM `/voiceseek/prod/dialer-url`)

---

## Only 6 Fields to Change (`voiceseek-backend-lt` → `voiceseek-dialer-lt`)

| Section | Exact Console Field Name | Value to Put |
|---|---|---|
| **Name & description** | **Launch template name** | `voiceseek-dialer-lt` |
| **Name & description** | **Template version description** | `v1 - Go Dialer ARM64 Golden AMI + IMDSv2 + tmpfs secrets` |
| **Source template** | **Launch template name** | **`voiceseek-backend-lt`** *(Version `1`)* |
| **Network settings** | **Security groups** | Remove `voiceseek-backend-sg` (`×`) → select **`sg-02ae6cbef7145be1c` (`voiceseek-dialer-sg`)** |
| **Resource tags** | **Update 3 of the 5 inherited tags** | 1. `Name` = **`voiceseek-dialer-ec2`**<br>2. **`Role`** = **`dialer`** *(CRITICAL for `fetch-secrets.sh`!)*<br>3. `Tier` = **`dialer`**<br>*(Keep `Environment=prod` & `Project=voiceseek`)* |
| **Advanced → IAM** | **IAM instance profile** | Change to **`voiceseek-dialer-ec2-role`** |

### User Data (`Advanced details → User data` — replace `backend` → `dialer`)

```bash
#!/usr/bin/env bash
set -euo pipefail
aws s3 cp "s3://voiceseek-prod-deploy-artifacts-043699392309/dialer/bootstrap-instance.sh" /tmp/bootstrap-instance.sh --region us-east-2
chmod +x /tmp/bootstrap-instance.sh
/tmp/bootstrap-instance.sh dialer voiceseek-prod-deploy-artifacts-043699392309 dialer/bundle.tar.gz
```

*(Double-check `Metadata version = V2 only (token required)` & `Allow tags in instance metadata = Enable` remained inherited before clicking **`Create launch template`**!)*
