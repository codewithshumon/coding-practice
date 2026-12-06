# AWS CloudTrail

## Short Summary (TL;DR)
* **What it is:** AWS's **security audit log**—records **every single AWS API call** made in your account (Console clicks, `aws` CLI, Terraform, IAM Role assumptions, EKS/EC2 actions).
* **How it works:** Captures who (`userIdentity`), what (`eventName` like `DeleteBucket` or `AuthorizeSecurityGroupIngress`), when (`eventTime`), from where (`sourceIPAddress`), and stores immutable logs in an encrypted **S3 bucket** (and optionally CloudWatch Logs for real-time alerts).
* **Real-world production use:** Answers *"Who opened port 22 to `0.0.0.0/0`?"*, *"Who deleted that RDS instance?"*, triggers Slack/PagerDuty alerts on root login or IAM changes, and satisfies SOC2/ISO-27001/PCI compliance.
* **Cost:** Viewing the last 90 days of **Event History** and your **first Management Events Trail** to S3 are **`$0.00` (free)**—you only pay tiny S3 storage costs (`~$0.023/GB-mo`). *(Data Events like every S3 `GetObject` cost `$0.10` per 100,000 events.)*

---

## 1. What Is CloudTrail?
**AWS CloudTrail** is the "black box flight recorder" of your AWS account. Every action taken by a human, CI pipeline, or AWS service is an API call recorded by CloudTrail.

---

## 2. How Does It Work?
1. **Management Events (Control Plane):** Tracks infrastructure changes (`RunInstances`, `CreateRole`, `PutBucketPolicy`, `ConsoleLogin`).
2. **Data Events (Data Plane — optional):** Tracks high-volume object-level operations (`s3:GetObject`, `lambda:InvokeFunction`).
3. **Delivery & Integrity:** CloudTrail delivers compressed JSON logs to a locked-down S3 bucket every ~5 minutes with **Log File Validation** (SHA-256 digests) so attackers cannot silently tamper with logs.

---

## 3. How It Is Used in Real-World Production Apps
* **Real-Time Security Alerts:** CloudTrail $\rightarrow$ CloudWatch Logs / EventBridge $\rightarrow$ SNS/Slack alert whenever:
  * Someone logs in as the **AWS Root User**.
  * A Security Group opens `0.0.0.0/0` on port `22` or `3306`.
  * Someone disables CloudTrail or changes an IAM Admin policy.
* **Multi-Account Organization Trail:** In AWS Organizations, one central Security account collects CloudTrail logs from all `dev`, `staging`, and `prod` accounts into one immutable S3 bucket.

---

## 4. What Is the Cost?
* **Event History (last 90 days in Console):** **`$0.00` (Free)**.
* **First Management Events Trail (all regions) to S3:** **`$0.00` for CloudTrail** (you only pay S3 storage, usually `<$1–$5/month`).
* **Additional Management Trails:** `$2.00` per 100,000 events.
* **Data Events (S3 `GetObject`/`PutObject`, Lambda invocations):** `$0.10` per 100,000 events (can get expensive on busy S3 buckets—enable only where needed!).
