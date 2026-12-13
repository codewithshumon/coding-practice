# Step 4 — Mini-Step 4.1: Create KMS CMK & Auto Scaling Key Policy (`iam-kms-secrets.tf`)

**Folder:** `instructions/step-04-iam-kms-and-secrets/`  
**Target File:** [`../../iam-kms-secrets.tf`](../../iam-kms-secrets.tf) (`L82-L148`)  
**Cost:** `$1.00/mo` when applied (`$0.00` local code)  
**Previous:** [`../step-03-security-waf-and-cli-check/04-run-fmt-init-and-validate.md`](../step-03-security-waf-and-cli-check/04-run-fmt-init-and-validate.md)  
**Next:** [`02-create-ec2-roles-profiles-and-policies.md`](./02-create-ec2-roles-profiles-and-policies.md)

---

## 1. What You Need to Do

In `iam-kms-secrets.tf`, define `data "aws_iam_policy_document" "kms"`, `aws_kms_key.main` (`enable_key_rotation = true`, `deletion_window_in_days = 7`), and `aws_kms_alias.main` (`alias/voiceseek-prod-kms`), trusting:
1. `arn:aws:iam::<account_id>:root` (`kms:*`, delegates usage to IAM policies).
2. `AWSServiceRoleForAutoScaling` (`kms:Encrypt`, `kms:Decrypt`, `kms:ReEncrypt*`, `kms:GenerateDataKey*`, `kms:DescribeKey`, plus `kms:CreateGrant` conditioned on `kms:GrantIsForAWSResource = true`).

---

## 2. Why We Are Doing It

* Because the Packer Golden AMI and EC2 EBS volumes are encrypted with your Customer-Managed Key, **EC2 Auto Scaling (`AWSServiceRoleForAutoScaling`)** must unlock the volume *before* EC2 boots. Without that key policy statement, ASG launches fail with `Client.InvalidKMSKey.InvalidState`.
* `enable_key_rotation = true` enforces automatic 365-day compliance rotation without changing the Key ID or breaking old backups.

---

## 3. What Will Happen After Doing It

* `alias/voiceseek-prod-kms` encrypts S3 (`media`, `deploy_artifacts`), RDS, ElastiCache, EBS, Secrets Manager, and CodePipeline artifacts uniformly.
