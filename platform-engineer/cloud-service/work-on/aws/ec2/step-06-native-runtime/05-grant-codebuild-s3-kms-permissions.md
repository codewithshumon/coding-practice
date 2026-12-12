# Step 6 — Mini-Step 6.3c-2: Grant S3 + KMS Write Permissions to `voiceseek-codebuild-role`

## Goal
Give `voiceseek-codebuild-role` (`arn:aws:iam::043699392309:role/service-role/voiceseek-codebuild-role`) least-privilege permission to upload KMS-encrypted deployment bundles (`dialer/`, `backend/`, `frontend/`) from CodeBuild's `post_build` phase into `s3://voiceseek-prod-deploy-artifacts-043699392309`.

> [!WARNING]
> **Do NOT click `Start build` before completing this mini-step.**
> Without these S3 + KMS permissions, `buildspec.yml` will compile all 3 apps and then fail during `post_build` with `AccessDenied` on `aws s3 cp --sse aws:kms`.

---

## Console Steps

1. In your CodeBuild **`voiceseek-prod-build`** screen, click the blue **`Service role`** link:
   - `arn:aws:iam::043699392309:role/service-role/voiceseek-codebuild-role`
   - *(Or press **`Alt+S`** → **IAM** → **Roles** → search **`voiceseek-codebuild-role`**).*
2. On the **Permissions** tab → click **Add permissions** → **Create inline policy**.
3. Switch to the **JSON** tab, replace everything with:

```json
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid": "UploadDeployBundlesToS3",
            "Effect": "Allow",
            "Action": [
                "s3:PutObject",
                "s3:GetObject",
                "s3:AbortMultipartUpload",
                "s3:ListMultipartUploadParts"
            ],
            "Resource": "arn:aws:s3:::voiceseek-prod-deploy-artifacts-043699392309/*"
        },
        {
            "Sid": "ListDeployArtifactsBucket",
            "Effect": "Allow",
            "Action": [
                "s3:ListBucket"
            ],
            "Resource": "arn:aws:s3:::voiceseek-prod-deploy-artifacts-043699392309"
        },
        {
            "Sid": "UseVoiceSeekKmsForS3Artifacts",
            "Effect": "Allow",
            "Action": [
                "kms:GenerateDataKey",
                "kms:GenerateDataKeyWithoutPlaintext",
                "kms:Decrypt",
                "kms:Encrypt",
                "kms:ReEncrypt*",
                "kms:DescribeKey"
            ],
            "Resource": "arn:aws:kms:us-east-2:043699392309:key/2c0f4c51-bd14-4da7-8aa7-e2cd8542cbb9"
        }
    ]
}
```

4. Click **Next**.
5. **Policy name:** `voiceseek-codebuild-s3-kms-write`
6. Click **Create policy**.
