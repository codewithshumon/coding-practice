# Mini-Step 10.8a: Create Amazon SNS Topic (`voiceseek-billing-alerts`) & Email Subscription

**Step:** Step 10 — FinOps Cost-Control & Safety Net (`step-10-cost-control-teardown`)  
**Mini-Step:** `10.8a`  
**Previous:** [01-teardown-checklist.md](./01-teardown-checklist.md)  
**Next:** `03-create-aws-budget.md`

---

## Cost Preview
- **Amazon SNS (`Standard` Topic + Email Subscription):** **`$0.00/mo`** (SNS Free Tier includes `1,000` email notifications/month free, zero idle hourly charge).
- **Region (`us-east-2` — Ohio):** `arn:aws:sns:us-east-2:043699392309:voiceseek-billing-alerts` works seamlessly with **AWS Budgets**.

---

## Where to Go in the AWS Console
1. Stay in **US East (Ohio) `us-east-2`**.
2. Search **`SNS`** (`Alt+S`) → **Simple Notification Service** → **Topics** → **Create topic**.

---

## Quick Reference Table (`Create topic`)

| Exact Console Field | Value to Put | Why |
|---|---|---|
| **Type** | **Standard** | Email subscriptions & AWS Budgets require **Standard** (`FIFO` does not support email). |
| **Name** | `voiceseek-billing-alerts` | Matches VoiceSeek naming convention (`$0.00`). |
| **Display name** | `VoiceSeek AWS Bill` | Appears as the sender name in alert emails. |
| **Encryption** | **Disabled** *(leave unchecked)* | Prevents needing a `$1/mo` KMS CMK for AWS Budgets (`budgets.amazonaws.com`). |
| **Access policy** | **Advanced** → add **`budgets.amazonaws.com`** `SNS:Publish` statement *(JSON below)* | Required so AWS Budgets can publish alerts to this topic! |

### Access Policy Statement to Add
Keep the default `Statement` array (`Sid: __default_statement_ID`) and append this second statement inside `"Statement": [ ... ]`:

```json
    {
      "Sid": "AWSBudgetsSNSPublishingPermissions",
      "Effect": "Allow",
      "Principal": {
        "Service": "budgets.amazonaws.com"
      },
      "Action": "SNS:Publish",
      "Resource": "arn:aws:sns:us-east-2:043699392309:voiceseek-billing-alerts",
      "Condition": {
        "StringEquals": {
          "aws:SourceAccount": "043699392309"
        },
        "ArnLike": {
          "aws:SourceArn": "arn:aws:budgets::043699392309:*"
        }
      }
    }
```

3. Click **Create topic**.

---

## Subscribe Your Email & Confirm
1. Inside **`voiceseek-billing-alerts`**, click **Create subscription**.
2. **Protocol:** **`Email`** → **Endpoint:** enter your email address → click **Create subscription**.
3. Open your email inbox, find **`AWS Notification - Subscription Confirmation`**, and click **`Confirm subscription`**!
