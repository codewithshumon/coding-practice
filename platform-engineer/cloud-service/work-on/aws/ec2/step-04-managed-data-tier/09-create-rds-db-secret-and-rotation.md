# Step 4 — Mini-Step 4.4: Store RDS Credentials Secret (`voiceseek/prod/db`)

## Goal
Store the PostgreSQL master credentials (`voiceseek_admin` / `VoiceSeekProdDb2026!`) and database connection metadata inside **AWS Secrets Manager** as **`voiceseek/prod/db`**, encrypted with your KMS CMK **`voiceseek-prod-kms`**, so **RDS Proxy (`4.5`)**, **NestJS Backend**, and **Go Dialer** can authenticate securely with zero hardcoded passwords.

---

## Where to Go
1. In the AWS Console top search bar (`Alt+S`), search **`Secrets Manager`** → open **Secrets Manager**.
2. Verify top-right region is **Ohio (`us-east-2`)**.
3. Click **`Store a new secret`** (orange button).

---

## Exact Console Field Configuration

### Screen 1 — Choose secret type

| Field Name | Exact Value to Enter / Select | Why We Use This Value & Important Notes |
|---|---|---|
| **Secret type** | Select **`Credentials for Amazon RDS database`** | Enables native RDS binding (`dbInstanceIdentifier`, `host`, `port`, `engine`, `dbname`, `username`, `password`) that **Amazon RDS Proxy** requires in Step `4.5`, and supports native AWS Lambda password rotation without custom rotation scripts. |
| **User name** | `voiceseek_admin` | Must match the exact **Master username** you entered when creating `voiceseek-prod-db`. |
| **Password** | `VoiceSeekProdDb2026!` | Must match the exact **Master password** you entered for `voiceseek-prod-db`. Secrets Manager stores it encrypted inside the secret JSON. |
| **Encryption key** | Select **`voiceseek-prod-kms`** (`2c0f4c51-bd14-4da7-8aa7-e2cd8542cbb9`) | **Critical!** Do **NOT** leave `(default) aws/secretsmanager`. Your IAM policies on `voiceseek-backend-ec2-role` and `voiceseek-dialer-ec2-role` grant `kms:Decrypt` on **`voiceseek-prod-kms`**. |
| **Database** *(Select which RDS database this secret will access)* | Select **`voiceseek-prod-db`** (`PostgreSQL`) | Links this secret directly to your RDS instance and auto-populates `host`, `port` (`5432`), and `engine` (`postgres`). *(Note: if `voiceseek-prod-db` is still `Creating` and doesn't show up yet, wait 1–2 minutes and click the **Refresh** button above the DB table!)* |

Click **`Next`**.

---

### Screen 2 — Configure secret

| Field Name | Exact Value to Enter / Select | Why We Use This Value & Important Notes |
|---|---|---|
| **Secret name** | `voiceseek/prod/db` | **EXACT MATCH REQUIRED!** Both `voiceseek-backend-ec2-role` and `voiceseek-dialer-ec2-role` have inline IAM policies explicitly scoped to `arn:aws:secretsmanager:us-east-2:043699392309:secret:voiceseek/prod/db*`. |
| **Description** | `VoiceSeek Production PostgreSQL RDS master credentials (us-east-2)` | Clear operational metadata for audits and engineers. |
| **Resource permissions** | *(Leave empty)* | EC2 instances already access this secret via their attached IAM Roles (`voiceseek-backend-ec2-role` & `voiceseek-dialer-ec2-role`) and KMS key policy. |
| **Replicate secret** | **Unchecked** | Single-Region deployment in `us-east-2` (`Ohio`). Cross-region replication adds duplicate secret charges. |
| **Tags** *(4 FinOps Tags)* | `Name` = `voiceseek/prod/db`<br>`Environment` = `prod`<br>`Project` = `voiceseek`<br>`Tier` = `data` | Matches VoiceSeek's standard cost-allocation & teardown tagging convention. |

Click **`Next`**.

---

### Screen 3 — Configure rotation *(Important Production vs. Bootstrap Decision)*

| Field Name | Exact Value to Enter / Select | Why We Use This Value & Important Notes |
|---|---|---|
| **Automatic rotation** | Leave **Unchecked** (OFF) for now | **Why OFF during bootstrap?**<br>1. `voiceseek-prod-db` may still be finishing `Creating` / `Backing-up` — enabling immediate rotation while RDS is not yet `Available` causes the rotation Lambda test connection to fail.<br>2. Enabling rotation deploys a CloudFormation stack + VPC Lambda inside your Private App subnets and requires adding an inbound `5432` rule for the rotation Lambda SG on `voiceseek-db-sg`.<br><br>**Real-World Production Practice:** Once RDS & apps are live (and fetching DB creds dynamically at runtime / via IAM auth + RDS Proxy, never static `.env`), you turn on **30-day Automatic rotation** using AWS's managed `SecretsManagerRDSPostgreSQLRotationSingleUser` (or `AlternatingUsers` for zero-downtime rotation!) inside your **Private App Subnets** using your **`voiceseek-prod-secretsmanager-vpce`** interface endpoint from Step 1. |

Click **`Next`**.

---

### Screen 4 — Review & Store

1. Verify:
   - **Secret type:** `Credentials for Amazon RDS database`
   - **Secret name:** `voiceseek/prod/db`
   - **Encryption key:** `voiceseek-prod-kms`
   - **DB instance:** `voiceseek-prod-db`
   - **Automatic rotation:** `Disabled`
2. Click **`Store`**!

---

## Verification & Immediate Next Step
1. Open **`voiceseek/prod/db`** in Secrets Manager → click **`Retrieve secret value`** and verify it contains `username`, `password`, `engine`, `host`, `port`, and `dbInstanceIdentifier` (note: RDS secret type stores `username` & `password` immediately, and `host`/`port` are populated or paired with RDS Proxy).
2. Send a screenshot of **`voiceseek/prod/db`** created (and let me know if **`voiceseek-prod-db`** now says **`Available`** in RDS!) — next (`4.5`) we create **Amazon RDS Proxy** (`voiceseek-prod-rds-proxy`)!
