# AWS Budgets & Amazon SNS Billing Alerts Q&A

**Provider:** AWS (`Billing & Cost Management` Global + `Amazon SNS` `us-east-2`)  
**Topic:** AWS Cost Budgets (`voiceseek-monthly-budget`), `Actual` vs `Forecasted` Thresholds, Amazon SNS (`voiceseek-billing-alerts`), `budgets.amazonaws.com` Resource Policies, and Production FinOps Guardrails

---

## Q1: What are AWS Budgets and Amazon SNS, how do `Actual` vs `Forecasted` alerts and `budgets.amazonaws.com` SNS permissions protect production AWS accounts from surprise bills, and how do teams use them in real-world production?

### Short Summary

**AWS Budgets** is AWS's FinOps watchdog service that monitors your real-time and projected cloud spending and fires alerts **before** a forgotten NAT Gateway, RDS instance, or EKS cluster turns into a painful credit card bill. **Amazon SNS (Simple Notification Service)** is AWS's managed pub/sub messaging bus (`Standard` topic `voiceseek-billing-alerts`) that delivers those budget alerts (and future CloudWatch alarms) to Email, Slack, SMS, or PagerDuty.

Together, **`voiceseek-monthly-budget`** (`Monthly`, `Recurring`, `Fixed`, `$0.00` for your first 2 budgets) + **`voiceseek-billing-alerts`** (`$0.00` inside SNS Free Tier) give your account permanent 24/7 cost protection across EC2, EKS, and every future AWS project.

---

### Detailed Explanation

#### 1. Easy Mental Model: The Smart Electricity Meter + Doorbell

* **Waiting for the Monthly AWS Invoice = Checking your electricity bill 30 days later:** By the time you see a `$200` bill, the NAT Gateways and ALBs have already been burning money for 4 weeks!
* **AWS Budgets (`voiceseek-monthly-budget`) = Smart Meter With 3 Early Alarms:**
  * **50% `Actual`:** *"Hey, you already crossed half your monthly budget!"*
  * **80% `Actual`:** *"Warning: 80% spent — shut down unused resources now!"*
  * **100% `Forecasted`:** *"Prediction: If your current daily burn rate continues, you WILL exceed 100% by month-end — fix it today while you've only spent a few dollars!"*
* **Amazon SNS (`voiceseek-billing-alerts`) = The Central Broadcast Megaphone:**
  * Instead of hardcoding your email everywhere, Budgets and future EKS CloudWatch Alarms all shout into **one SNS topic**. Today Email (`work.shumonkhan@gmail.com`) listens; tomorrow you can plug Slack, Discord, or Lambda right into the same topic without editing every alarm!

---

#### 2. How AWS Budgets + SNS Work Under the Hood

1. **AWS Budgets Evaluates Billing Data Multiple Times Daily:**
   * Checks `Unblended costs` across `All AWS services` globally (`us-east-1`, `us-east-2`, etc.).
2. **Email Recipient Verification + SNS Confirmation (Two Separate Opt-Ins!):**
   * **AWS Budgets Email Verification** (required for recipients added after September 30, 2026) verifies that you own `work.shumonkhan@gmail.com` directly inside Billing (`1/1 email verified`).
   * **SNS Email Subscription Confirmation** requires clicking `Confirm subscription` in the email (`Status: Confirmed`) before SNS forwards messages.
3. **Why SNS Needs an Explicit `budgets.amazonaws.com` Resource Policy:**
   * By default, an SNS topic's `Basic` policy says **`Only the topic owner`** (`043699392309` IAM users/roles) may publish.
   * AWS Budgets runs as an **AWS service principal (`budgets.amazonaws.com`)**, NOT an IAM user — so switching to **`Advanced`** and adding `Principal: { "Service": "budgets.amazonaws.com" }` with `aws:SourceAccount` and `aws:SourceArn` conditions is mandatory for delivery!

---

#### 3. Explaining Everything We Configured

| Component | Exact Configuration | Why We Chose It |
|---|---|---|
| **SNS Topic (`voiceseek-billing-alerts`)** | `Standard` (not `FIFO`), `us-east-2`, Encryption **Disabled**, `Advanced` policy allowing `budgets.amazonaws.com` | Email protocol & AWS Budgets only work with `Standard` topics; disabling SSE-KMS avoids a `$1/mo` CMK cost (`$0.00`). |
| **SNS Subscription** | Protocol: `Email` (`work.shumonkhan@gmail.com`), **`Confirmed`** | Free (`1,000` emails/mo in SNS Free Tier). |
| **Budget Type & Scope** | `Customize (advanced)` → `Cost budget`, `Monthly`, `Recurring`, `Fixed`, `All AWS services` | Tracks every region and service globally; first 2 budgets without auto-actions cost **`$0.00/mo`**. |
| **3 Alert Thresholds** | `50% Actual`, `80% Actual`, **`100% Forecasted`** → both direct Email + SNS ARN | `Forecasted` catches runaway NAT/EKS/GPU bills days before `Actual` reaches 100%! |
| **Budget Actions** | None attached (`0 actions`) | Keeps the budget inside AWS's `$0.00` free tier (`Budget Actions` or IAM auto-freeze policies are only added in strict enterprise sandboxes). |

---

#### 4. How FinOps Cost Alerts Are Used in Real-World Production

1. **Multi-Account Organization Budgets + Anomaly Detection:**
   * Enterprises put **$0-spend Zero-Spend Budgets** on sandbox/dev accounts and **AWS Cost Anomaly Detection** (free ML alerts!) to detect sudden spikes like a runaway EKS node autoscaler or accidental `p4d` GPU launch within 24 hours.
2. **SNS → Slack / Microsoft Teams (`AWS Chatbot`):**
   * Instead of flooding personal inboxes, production teams subscribe **AWS Q Developer / Chatbot (Lambda)** to the SNS billing topic so alerts post straight into `#cloud-finops` with the exact top-spending service.
3. **Automated Sandbox Kill-Switch (`Budget Actions` / Lambda):**
   * Training/university AWS accounts attach a `Budget Action` or EventBridge rule that automatically attaches `DenyAll` or runs a stop-EC2/RDS Lambda if a monthly budget hits 100%.

---

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — Leaving Budget Amount at `$100` Default:**
  * Always double-check the final `Budgets Overview` table (`$10.00` vs `$100.00`) — a `$100` budget won't fire your 50% alert until you've already spent `$50`!
* **Gotcha 2 — AWS Budgets Is Free (Up to 2 Budgets); CloudWatch Billing Alarms Are Separate:**
  * First **2 AWS Budgets** = `$0.00`. CloudWatch Billing Metrics live strictly in `us-east-1` (first 10 CloudWatch alarms are also Free Tier, using SNS in `us-east-1`).
* **Gotcha 3 — `SNS:Publish` Fails Silently Without `budgets.amazonaws.com` Condition:**
  * Always verify your SNS topic **Access policy** includes `"Service": "budgets.amazonaws.com"` with `aws:SourceAccount` so confused-deputy security rules pass cleanly.
