# Amazon EventBridge (Event Bus & Scheduler)

## Short Summary (TL;DR)
* **What it is:** AWS's serverless **event bus and cron scheduler**—routes real-time AWS state changes, SaaS webhooks, and scheduled jobs to Lambda, SQS, SNS, or ECS Tasks.
* **How it works:** **Rules** match incoming JSON events (e.g., `EC2 Spot Instance Interruption Warning` or `GuardDuty Finding`) or **EventBridge Scheduler** cron expressions (`cron(0 20 * * ? *)`), then invoke targets automatically.
* **Real-world production use:** FinOps automation (stop `dev` EC2/RDS at 8 PM, start at 8 AM), security alerts (GuardDuty/IAM changes $\rightarrow$ Slack), ECR image-push triggers, and serverless cron jobs replacing brittle EC2 crontabs.
* **Cost:** **All AWS-service events (EC2, ECR, GuardDuty, Health) are `$0.00` (Free)!** Custom app events cost `$1.00` per million events, and **EventBridge Scheduler** gives **14 million free scheduled invocations/month**!

---

## 1. What Is EventBridge?
**Amazon EventBridge** (formerly CloudWatch Events) is the nervous system of AWS automation. Every time something happens in AWS—an EC2 Spot warning, an ECR image push, an RDS failover—AWS emits an EventBridge event automatically.

---

## 2. How Does It Work?
1. **Default Event Bus:** Receives events from 200+ AWS services in real time.
2. **Pattern Matching Rules:** Filter JSON events (e.g., `source: ["aws.guardduty"]`, `detail.severity >= 7`) and route to Lambda, SQS, or SNS.
3. **EventBridge Scheduler:** Modern, scalable cron/one-time scheduler supporting timezones (`Asia/Dhaka`, `America/New_York`) and automatic retries + DLQs.

---

## 3. How It Is Used in Real-World Production Apps
* **FinOps Auto-Shutdown:** Schedule a Lambda at 8 PM weekdays to stop `dev`/`staging` clusters and save ~65% on non-prod compute.
* **Spot Instance Graceful Drain:** Listen for the 2-minute EC2 Spot interruption event and cordon/drain the node cleanly before termination.
* **Security Auto-Remediation:** Trigger a Lambda if someone makes an S3 bucket public or creates an IAM access key.

---

## 4. What Is the Cost?
* **AWS Service Events:** **`$0.00` (100% Free)**.
* **Custom / Partner Events:** `$1.00` per 1 million events published.
* **EventBridge Scheduler:** **14 million invocations/month FREE** (always free), then `$1.00` per million.
