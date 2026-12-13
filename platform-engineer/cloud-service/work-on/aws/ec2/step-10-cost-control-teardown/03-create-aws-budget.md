# Mini-Step 10.8b: Create Monthly Cost Budget (`voiceseek-monthly-budget`)

**Step:** Step 10 — FinOps Cost-Control & Safety Net (`step-10-cost-control-teardown`)  
**Mini-Step:** `10.8b`  
**Previous:** [02-create-sns-billing-topic.md](./02-create-sns-billing-topic.md)  
**Next:** Terraform IaC Blueprint (`infra/`) → Amazon EKS (`eks/`)

---

## Cost Preview
- **AWS Budgets (`Monthly cost budget`):** **`$0.00/month`** (first **2 budgets** without auto-actions are completely free in AWS!).

---

## Where to Go in the AWS Console
1. Search **`Budgets`** (`Alt+S`) → **AWS Budgets** (under Billing and Cost Management) → **Create budget**.

---

## Quick Reference Table (`Create budget`)

| Wizard Step | Exact Console Field | Value to Put |
|---|---|---|
| **Step 1: Choose budget type** | **Budget setup** | **Customize (advanced)** *(so we can attach our SNS topic + multiple thresholds!)* |
| | **Budget types** | **Cost budget - Recommended** → **Next** |
| **Step 2: Set your budget** | **Budget name** | `voiceseek-monthly-budget` |
| | **Period** | **Monthly** |
| | **Budget renewal type** | **Recurring budget** |
| | **Budgeting method** | **Fixed** |
| | **Budgeted amount (`$`)** | **`5.00`** *(or `10.00` during EKS practice — alerts you early before a big bill!)* |
| | **Budget scope** | **All AWS services** *(default — protects every region & service)* → **Next** |
| **Step 3: Configure alerts** | **Alert 1** | Threshold: **`50` %** of budgeted amount (`$2.50`), Trigger: **`Actual`**<br>• **Email recipients:** `work.shumonkhan@gmail.com`<br>• **Amazon SNS Alerts:** `arn:aws:sns:us-east-2:043699392309:voiceseek-billing-alerts` |
| | **Alert 2** | Threshold: **`80` %** (`$4.00`), Trigger: **`Actual`** → same Email + SNS ARN |
| | **Alert 3** | Threshold: **`100` %** (`$5.00`), Trigger: **`Forecasted`** *(warns you BEFORE month-end if current daily burn rate will exceed `$5`!)* → same Email + SNS ARN → **Next** |
| **Step 4: Attach actions** | *(Optional)* | Skip (**Next**) |
| **Step 5: Review** | | Click **Create budget** |
