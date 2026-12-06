# AWS SQS & SNS (Queues & Pub/Sub Messaging)

## Short Summary (TL;DR)
* **What they are:** Fully managed, serverless messaging services—**SNS (Simple Notification Service)** is **pub/sub** (1-to-many push notifications), and **SQS (Simple Queue Service)** is a **durable message queue** (1-to-1 pull with retries & Dead-Letter Queues).
* **How they work:** Producers publish events to an **SNS Topic**; SNS fans out copies to multiple **SQS Queues**, Lambda functions, or Slack/email endpoints; worker Pods poll SQS, process jobs, and delete messages—failed messages automatically move to a **DLQ (Dead-Letter Queue)**.
* **Real-world production use:** Decouples heavy/slow tasks (sending emails, generating PDFs, resizing images, processing webhooks) from fast HTTP APIs (`node-api` returns `202 Accepted` in 10 ms instead of timing out), and fans out billing/notification/analytics events reliably.
* **Cost:** **Pay-per-request, `$0` idle cost!** Both have a permanent **1 million free requests/month**, then **`$0.40` per million** (SQS Standard) and **`$0.50` per million** (SNS publishes).

---

## 1. What Are SQS & SNS?
* **SNS (Pub/Sub):** "Shout to everyone listening." One event (`OrderPlaced`) is pushed simultaneously to Email service, Inventory service, and Analytics service.
* **SQS (Queue):** "Hold jobs safely until a worker finishes them." Supports **Standard** (near-unlimited throughput, at-least-once delivery) and **FIFO** (strict ordering, exactly-once processing).

---

## 2. How Does It Work?
1. **Fan-Out Pattern (SNS $\rightarrow$ SQS):** `node-api` publishes `OrderCreated` to an SNS Topic $\rightarrow$ SNS delivers a copy to `email-queue` (SQS) and `invoice-queue` (SQS).
2. **Visibility Timeout & Retries:** When `python-api` pulls a message from SQS, SQS hides it for e.g. `30s`. If `python-api` crashes before deleting it, the message becomes visible again for another Pod to retry!
3. **Dead-Letter Queue (DLQ):** After e.g. `3` failed attempts (`maxReceiveCount = 3`), SQS moves the poison message to a DLQ so it doesn't block or crash workers forever.
4. **KEDA Autoscaling:** In EKS, **KEDA** scales worker Pods from `0` $\rightarrow$ `20` automatically based on SQS queue depth!

---

## 3. How It Is Used in Real-World Production Apps
* **Fast APIs + Async Workers:** User uploads a video or places an order $\rightarrow$ API pushes a message to SQS and returns `202 Accepted` immediately $\rightarrow$ background workers process it asynchronously.
* **CloudWatch Alarms $\rightarrow$ SNS $\rightarrow$ PagerDuty / Slack:** Every production CloudWatch alarm publishes to an SNS Topic wired to on-call alerts.

---

## 4. What Is the Cost?
* **SQS:** First **1 million requests/month FREE** (always free); then **`$0.40` per million** (Standard) or `$0.50` per million (FIFO). Use **Long Polling (`WaitTimeSeconds = 20`)** so empty polls don't waste requests!
* **SNS:** First **1 million publishes/month FREE** (always free); then **`$0.50` per million** publishes + `$0.00` for delivering to SQS or Lambda!
