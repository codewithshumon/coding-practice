# Step 4 — Mini-Step 4.3: Create Secrets Containers & SSM Parameters (`iam-kms-secrets.tf`)

**Folder:** `instructions/step-04-iam-kms-and-secrets/`  
**Target File:** [`../../iam-kms-secrets.tf`](../../iam-kms-secrets.tf) (`L62-L80`, `L252-L283`)  
**Cost:** Secrets Manager `$0.40/secret/mo` when applied; SSM Standard `$0.00`  
**Previous:** [`02-create-ec2-roles-profiles-and-policies.md`](./02-create-ec2-roles-profiles-and-policies.md)  
**Next:** [`../step-05-storage-and-managed-data/01-create-kms-s3-buckets-and-lifecycles.md`](../step-05-storage-and-managed-data/01-create-kms-s3-buckets-and-lifecycles.md)

---

## 1. What You Need to Do

1. Create `aws_secretsmanager_secret.app` (`for_each = toset(["jwt", "telephony"])`, KMS encrypted, `recovery_window_in_days = 0`) — intentionally **without** `aws_secretsmanager_secret_version`.
2. Create `aws_ssm_parameter.app` (`for_each = local.ssm_app_parameters`, `tier = "Standard"`) for `/cors-origin`, `/dialer-concurrency`, `/log-level`, and `/frontend/api-url`.

---

## 2. Why We Are Doing It

* **No Secret Values in `.tf` Files:** Anything placed in `aws_secretsmanager_secret_version` gets stored in plaintext inside `terraform.tfstate`. Creating only containers lets you inject real Twilio/OpenAI/JWT keys out-of-band (`push-aws/step-04/`).
* **SSM Standard Parameters (`$0.00`):** Lets you change log level or dialer concurrency without rebuilding Golden AMIs. (`recovery_window_in_days = 0` allows clean lab destroy/re-apply.)

---

## 3. What Will Happen After Doing It

* `voiceseek/prod/jwt` and `voiceseek/prod/telephony` containers exist ready for out-of-band secret values, and 4 `$0.00` SSM parameters are available immediately to `fetch-secrets.sh`.
