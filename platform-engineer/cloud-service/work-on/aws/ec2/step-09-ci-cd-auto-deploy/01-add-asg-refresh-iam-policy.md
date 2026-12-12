# Mini-Step 9.2a: Grant `voiceseek-codebuild-role` Least-Privilege ASG Instance Refresh Permission

**Step:** Step 9 — Zero-Downtime CD Auto-Deploy (`step-09-ci-cd-auto-deploy`)  
**Mini-Step:** `9.2a`  
**Previous:** [01-update-cname-and-verify.md](../step-08-dns-verification/01-update-cname-and-verify.md)  
**Next:** `02-create-codebuild-deploy-project.md` (`voiceseek-prod-deploy`)

---

## Architecture Choice for Stage 3 (`Deploy`)
* Because our Golden AMI (`ami-096aab03fcd2eeab9`) does **not** install `codedeploy-agent` and already boots cleanly via S3 `bootstrap-instance.sh`, the cleanest zero-downtime Stage 3 deployment is a lightweight **CodeBuild Deploy stage (`voiceseek-prod-deploy`)** calling:
  * `aws autoscaling start-instance-refresh` with **`MinHealthyPercentage: 100`**, **`MaxHealthyPercentage: 200`**, **`InstanceWarmup: 180`**.
* **How zero downtime works:** For each ASG (`dialer`, `backend`, `frontend`), ASG launches **1 brand-new EC2** pulling the freshly built S3 `bundle.tar.gz`, waits until the Target Group marks it **`Healthy`**, and **only then** drains (`30s`) and terminates the old EC2!

---

## Where to Go in the AWS Console
1. Search **`IAM`** (`Alt+S`) → **Roles** → search **`voiceseek-codebuild-role`** (`service-role/voiceseek-codebuild-role`).
2. Under **Permissions policies**, click **Add permissions** → **Create inline policy** → switch to **JSON** tab.

---

## Exact JSON Policy (`voiceseek-codebuild-asg-refresh`)

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "TriggerVoiceSeekASGRefresh",
      "Effect": "Allow",
      "Action": [
        "autoscaling:StartInstanceRefresh",
        "autoscaling:CancelInstanceRefresh"
      ],
      "Resource": "arn:aws:autoscaling:us-east-2:043699392309:autoScalingGroup:*:autoScalingGroupName/voiceseek-*"
    },
    {
      "Sid": "ReadASGAndRefreshStatus",
      "Effect": "Allow",
      "Action": [
        "autoscaling:DescribeInstanceRefreshes",
        "autoscaling:DescribeAutoScalingGroups"
      ],
      "Resource": "*"
    }
  ]
}
```

3. Click **Next** → **Policy name:** `voiceseek-codebuild-asg-refresh` → **Create policy** *(Cost: `$0.00`)*.
