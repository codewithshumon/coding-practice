# EKS Step 0 — Mini-Step 0.1: Re-Create `$0.00` AWS Billing Budget Alert & Check EKS Tools

**Folder:** `eks/step-00-budget-and-prereqs/`  
**Region:** `us-east-2` (Ohio) *(Note: AWS Budgets is a **Global** billing service)*  
**Cost:** **`$0.00`** *(First 2 AWS Budgets are free; SNS email notifications up to 1,000/mo are free)*  
**Why First:** Unlike EC2 Free Tier, the **Amazon EKS Control Plane costs `$0.10/hr` (`~$2.40/day`)** the instant it is created. Because our previous `terraform destroy` also removed the imported `voiceseek-monthly-budget` + `voiceseek-billing-alerts`, we restore that **`$0.00` safety net** *before* creating a single EKS resource!

---

## 1. Where to Go in the AWS Console (Option A — Console, ~2 min)

1. Press **`Alt + S`** → type **`Budgets`** → open **AWS Billing and Cost Management → Budgets**.
2. Click **`Create budget`**.

---

## 2. Quick Reference Table (Every Single Field on Screen)

| # | Exact Console Field Name | Value to Put | Cost Impact | Mutability |
|---|---|---|---|---|
| 1 | **Budget setup** | **`Use a template (simplified)`** *(or `Customize (advanced)`)* | `$0.00` | N/A |
| 2 | **Templates - new** | **`Monthly cost budget`** | `$0.00` | N/A |
| 3 | **Budget name** | **`voiceseek-monthly-budget`** | `$0.00` | Immutable (recreate to rename) |
| 4 | **Enter your budgeted amount ($)** | **`10`** *(or `15` for EKS labs)* | `$0.00` | Mutable anytime |
| 5 | **Email recipients** | **`work.shumonkhan@gmail.com`** | `$0.00` | Mutable anytime |

*(Using `Use a template (simplified)` → `Monthly cost budget` automatically creates `85% Actual`, `100% Actual`, and `100% Forecasted` email alerts!)*

### Alternative Option B — Fast 10-Second AWS CLI Setup (`$0.00`)
If you prefer creating both the SNS topic (`voiceseek-billing-alerts`) and Monthly Budget via terminal (after verifying `aws sts get-caller-identity` with `AWS_PROFILE=terraform` or `aws login --profile default`):

```bash
# 1. Create SNS topic & subscribe email
TOPIC_ARN=$(aws sns create-topic --name voiceseek-billing-alerts --region us-east-2 --query 'TopicArn' --output text)
aws sns subscribe --topic-arn "$TOPIC_ARN" --protocol email --notification-endpoint work.shumonkhan@gmail.com --region us-east-2

# 2. Allow AWS Budgets to publish to the SNS topic
aws sns set-topic-attributes \
  --topic-arn "$TOPIC_ARN" \
  --attribute-name Policy \
  --region us-east-2 \
  --attribute-value '{
    "Version": "2012-10-17",
    "Statement": [{
      "Sid": "AllowAWSBudgetsToPublish",
      "Effect": "Allow",
      "Principal": {"Service": "budgets.amazonaws.com"},
      "Action": "SNS:Publish",
      "Resource": "'"$TOPIC_ARN"'"
    }]
  }'

# 3. Create $10/month budget with 50% / 80% Actual + 100% Forecasted alerts
aws budgets create-budget \
  --account-id 043699392309 \
  --budget '{
    "BudgetName": "voiceseek-monthly-budget",
    "BudgetLimit": {"Amount": "10.00", "Unit": "USD"},
    "TimeUnit": "MONTHLY",
    "BudgetType": "COST"
  }' \
  --notifications-with-subscribers '[
    {"Notification":{"NotificationType":"ACTUAL","ComparisonOperator":"GREATER_THAN","Threshold":50,"ThresholdType":"PERCENTAGE"},"Subscribers":[{"SubscriptionType":"SNS","Address":"'"$TOPIC_ARN"'"}]},
    {"Notification":{"NotificationType":"ACTUAL","ComparisonOperator":"GREATER_THAN","Threshold":80,"ThresholdType":"PERCENTAGE"},"Subscribers":[{"SubscriptionType":"SNS","Address":"'"$TOPIC_ARN"'"}]},
    {"Notification":{"NotificationType":"FORECASTED","ComparisonOperator":"GREATER_THAN","Threshold":100,"ThresholdType":"PERCENTAGE"},"Subscribers":[{"SubscriptionType":"SNS","Address":"'"$TOPIC_ARN"'"}]}
  ]'
```

*(Then open Gmail and click **Confirm subscription** on the AWS SNS email!)*

---

## 3. Field-by-Field Deep Explanation

### Field 1: `Budget setup`
* **Value:** `Use a template (simplified)` *(or CLI `create-budget`)*
* **Why:** Sets up monthly cost tracking and standard threshold alerts cleanly without needing multi-account Cost Category filters.
* **Everything You Need to Know:** In enterprise multi-account setups (AWS Organizations), platform teams switch to **Customize (advanced)** with cost allocation tags (`Project=voiceseek`, `Cluster=eks-prod`) so each squad gets its own alert.

### Field 2: `Budget name`
* **Value:** `voiceseek-monthly-budget`
* **Why:** Clear, account-unique name matching our previous FinOps convention.
* **Everything You Need to Know:** AWS allows up to **2 free Budgets** per account (additional standard monitoring budgets cost `$0.02/day`). Budget names cannot be renamed in place.

### Field 3: `BudgetLimit` / `Enter your budgeted amount ($)`
* **Value:** `10.00` USD
* **Why:** High enough to allow short EKS practice sessions (`$0.10/hr` control plane + `2 × t4g.small` worker nodes `~$0.034/hr`), yet low enough to immediately email you if a cluster or NAT Gateway is accidentally left running over a weekend!
* **Everything You Need to Know:** Budgets evaluate roughly **every 8–12 hours** (not real-time second-by-second). They **alert only** — they do **not** automatically terminate your EKS cluster unless you attach an IAM Budget Action.

### Field 4: `Email recipients` / `SNS Topic`
* **Value:** `work.shumonkhan@gmail.com` (via `voiceseek-billing-alerts` SNS Topic)
* **Why:** Gives instant email delivery and lets us attach **CloudWatch Alarms** (e.g., ALB 5xx spikes, unhealthy pods/nodes) to the exact same SNS topic later in Step 10!
* **Everything You Need to Know:** An SNS email subscription sits in **`PendingConfirmation`** (silently dropping alerts!) until you click **Confirm subscription** inside Gmail.

---

## 4. Check Local EKS CLI Tools (`$0.00` — Run on Your Laptop Now)

While you confirm the billing budget, check which Kubernetes & CI tools are already installed locally:

```bash
for cmd in aws terraform kubectl helm eksctl docker; do
  if command -v "$cmd" >/dev/null 2>&1; then
    echo "[OK] $cmd -> $(command -v "$cmd")"
  else
    echo "[MISSING] $cmd"
  fi
done
```

---

## 5. Verification & Immediate Next Step
1. Confirm **`voiceseek-monthly-budget`** shows active in Billing → Budgets (and SNS email shows **Confirmed** if using Option B).
2. Paste the tool-check output above (`aws`, `terraform`, `kubectl`, `helm`, `eksctl`, `docker`).
3. Confirm your two EKS preferences so we generate **Step 1 (`EKS VPC & Subnets`)** tailored cleanly:
   - **Build method:** AWS Console + CLI (learn every screen) OR Terraform IaC from the start?
   - **Jenkins host (for Step 9):** Inside EKS (Helm + Rootless BuildKit) OR Local Docker on your laptop (cheapest) OR dedicated EC2?
