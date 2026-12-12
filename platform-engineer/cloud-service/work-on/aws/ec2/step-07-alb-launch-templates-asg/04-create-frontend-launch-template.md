# Mini-Step 7.2a: Create Frontend Launch Template (`voiceseek-frontend-lt`) (`$0.00` FREE)

**Step:** Step 7 — Target Groups, ALBs, Launch Templates & Tiered ASGs (`step-07-alb-launch-templates-asg`)  
**Mini-Step:** `7.2a`  
**Previous:** [03-create-dialer-target-group.md](./03-create-dialer-target-group.md) (`voiceseek-dialer-tg` on `:8080`)  
**Next:** `05-create-backend-launch-template.md` (`voiceseek-backend-lt`)

---

## Where to Go in the AWS Console

1. In the left EC2 sidebar under **Instances**, click **`Launch Templates`** (or press `Alt+S` → `Launch Templates`).
2. Confirm **`US East (Ohio) us-east-2`** in the top-right.
3. Click **`Create launch template`**.

---

## Quick Reference Table (`Create launch template`)

| Section | Exact Console Field Name | Value to Put | Cost Impact |
|---|---|---|---|
| **Launch template name** | **Launch template name** | `voiceseek-frontend-lt` | `$0.00` |
| **Launch template name** | **Template version description** | `v1 - Ubuntu 24.04 ARM64 Golden AMI + IMDSv2 + tmpfs secrets` | `$0.00` |
| **Launch template name** | **Auto Scaling guidance** | Check **`Provide guidance to help me set up a template that I can use with EC2 Auto Scaling`** | `$0.00` |
| **Application & OS Images** | **My AMIs → Owned by me** | **`ami-096aab03fcd2eeab9`** (`voiceseek-prod-base-v1-1796843065`) | `$0.00` |
| **Instance type** | **Instance type** | **`t4g.micro`** (`2 vCPUs, 1 GiB` ARM64 Free Tier) | `$0.00` template (`750 hrs/mo` Free Tier when running) |
| **Key pair (login)** | **Key pair name** | **`Don't include in launch template`** *(zero SSH ports; SSM Session Manager only!)* | `$0.00` |
| **Network settings** | **Subnet** | **`Don't include in launch template`** *(ASG distributes across Private App `2a/2b/2c`)* | `$0.00` |
| **Network settings** | **Firewall (security groups)** | **Select existing security group** → **`sg-07c9203d516c66299` (`voiceseek-frontend-sg`)** | `$0.00` |
| **Configure storage** | **Volume 1 (`/dev/sda1`)** | Keep Golden AMI **`20 GiB gp3`**, `Delete on termination = Yes`, **`Encrypted = Yes`** | Free until instance boots |
| **Resource tags** | **5 Tags** *(add each with `Resource types`)* | 1. `Name` = `voiceseek-frontend-ec2` (`Instances`, `Volumes`)<br>2. **`Role` = `frontend`** (`Instances`) *(REQUIRED for `fetch-secrets.sh`!)*<br>3. `Environment` = `prod` (`Instances`, `Volumes`)<br>4. `Project` = `voiceseek` (`Instances`, `Volumes`)<br>5. `Tier` = `frontend` (`Instances`, `Volumes`) | `$0.00` |
| **Advanced → IAM** | **IAM instance profile** | **`voiceseek-frontend-ec2-role`** | `$0.00` |
| **Advanced → Monitoring** | **Detailed CloudWatch monitoring** | **`Disable`** (`$0.00` 5-min free basic monitoring; or `Enable` = ~$2.10/instance/mo for 1-min metrics) | `$0.00` if Disabled |
| **Advanced → Metadata** | **Metadata accessible** | **`Enabled`** | `$0.00` |
| **Advanced → Metadata** | **Metadata version** | **`V2 only (token required)`** | `$0.00` |
| **Advanced → Metadata** | **Metadata response hop limit** | **`1`** | `$0.00` |
| **Advanced → Metadata** | **Allow tags in instance metadata** | **`Enabled`** *(CRITICAL so IMDSv2 exposes `tags/instance/Role`!)* | `$0.00` |

### User Data (`Advanced details → User data`)
Paste this exact bash script at the bottom under **User data**:

```bash
#!/usr/bin/env bash
set -euo pipefail
aws s3 cp "s3://voiceseek-prod-deploy-artifacts-043699392309/frontend/bootstrap-instance.sh" /tmp/bootstrap-instance.sh --region us-east-2
chmod +x /tmp/bootstrap-instance.sh
/tmp/bootstrap-instance.sh frontend voiceseek-prod-deploy-artifacts-043699392309 frontend/bundle.tar.gz
```

*(Leave **`User data has already been base64 encoded`** UNCHECKED — AWS automatically base64-encodes plain text scripts pasted here!)*
