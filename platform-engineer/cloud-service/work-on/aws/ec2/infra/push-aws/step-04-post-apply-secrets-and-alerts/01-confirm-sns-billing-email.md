# Step 4 — Mini-Step 4.1: Confirm SNS Billing Subscription Email

**Folder:** `push-aws/step-04-post-apply-secrets-and-alerts/`  
**Cost:** `$0.00`  
**Previous:** [`../step-03-plan-and-apply/03-inspect-terraform-outputs.md`](../step-03-plan-and-apply/03-inspect-terraform-outputs.md)  
**Next:** [`02-populate-jwt-and-telephony-secrets.md`](./02-populate-jwt-and-telephony-secrets.md)

---

## 1. What You Need to Do

1. Open Gmail (`work.shumonkhan@gmail.com`) and look for **`AWS Notification - Subscription Confirmation`**.
2. Click **`Confirm subscription`**.
3. Verify the subscription status changed from `PendingConfirmation` → `Confirmed`:
   ```bash
   aws sns list-subscriptions-by-topic \
     --topic-arn "$(cd /mnt/D/acoscale-company/voiceseek/infra && terraform output -raw billing_sns_topic_arn)" \
     --region us-east-2 --output table
   ```

---

## 2. Why We Are Doing It

* Terraform can create an `aws_sns_topic_subscription`, **but AWS requires a human email click** (`Confirm subscription`) to prevent spam abuse before SNS delivers any budget alert emails.
* Doing this right after `terraform apply` guarantees your `$10.00` monthly budget watchdog (`50%` Actual, `80%` Actual, `100%` Forecasted) can reach your inbox immediately.

---

## 3. What Will Happen After Doing It

* `SubscriptionArn` changes from `PendingConfirmation` to a real ARN in the `list-subscriptions-by-topic` table.
* All future budget threshold alerts deliver to `work.shumonkhan@gmail.com` (`$0.00`).
