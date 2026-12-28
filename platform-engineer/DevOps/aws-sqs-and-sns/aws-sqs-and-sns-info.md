# AWS SQS and SNS (Decoupled Queues, Pub/Sub & Fan-Out)

## Short Summary (TL;DR)
* **What it is:** AWS's serverless messaging duo—**SQS** (durable point-to-point **message queue** for async workers) and **SNS** (instant **pub/sub topic** fanning messages out to many subscribers/alerts).
* **How it works:** Producers send events to **SNS** or **SQS**; consumers pull from SQS (hiding messages via `visibility_timeout` until deleted on success, sending poison pills to a **DLQ** after `maxReceiveCount`).
* **Real-world production use:** Async emails/PDFs/video jobs, smoothing traffic spikes without overwhelming DBs, **SNS → multiple SQS fan-out**, and routing **CloudWatch/Budget alerts** via SNS.
* **Cost:** **Always Free Tier: 1M SQS requests + 1M SNS publishes/month**; then `$0.40/M` SQS requests!

---

## 1. SQS vs SNS (And Why Teams Combine Them)
* **SNS = Push / Pub-Sub (1-to-Many):** Broadcasts an event instantly to email, SMS, Slack webhook, Lambda, or multiple SQS queues simultaneously.
* **SQS = Pull / Queue (1-to-1 Work Queue):** Buffers jobs safely for workers to process at their own pace (retry + DLQ built in!).

---

## 2. How Does It Work?
1. **Standard vs FIFO:** Standard = unlimited throughput, *at-least-once*, best-effort order (make workers **idempotent!**). FIFO (`.fifo`) = exact ordering + dedupe, lower throughput.
2. **Always Attach a DLQ:** Configure a **Dead-Letter Queue** (`maxReceiveCount: 3–5`) and alarm on DLQ depth `> 0` so failing messages never vanish silently or loop forever.
3. **Long Polling:** Set `receive_wait_time_seconds = 20` to cut empty-poll costs and latency.

---

## 3. How It Is Used in Real-World Production Apps
* **Fan-Out Pattern:** `OrderPlaced` → **SNS Topic** → `email-queue` (SQS) + `analytics-queue` (SQS) + `billing-queue` (SQS) — independently scaled with KEDA or Lambda!

---

## 4. What Is the Cost?
* **1M free/mo**; practically pennies for small/medium apps.
