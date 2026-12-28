# AWS Lambda (Serverless Functions, Event Triggers & Cold Starts)

## Short Summary (TL;DR)
* **What it is:** AWS's **serverless Function-as-a-Service (FaaS)** running code on demand in response to HTTP requests, queues, schedules, or S3 uploads—**zero servers to manage, scales to zero**.
* **How it works:** Executes isolated microVMs (Firecracker) on trigger (API Gateway/ALB, SQS, SNS, S3, EventBridge, DynamoDB Streams) for up to **15 minutes** max duration, billed per request + GB-second.
* **Real-world production use:** Glue automation (billing/security alerts, S3 thumbnail/CSV processing, EventBridge cron ops), bursty webhooks, and lean serverless APIs.
* **Cost:** **Always Free Tier: 1M requests + 400,000 GB-sec/month** — tiny ops scripts literally cost **`$0.00/mo`**!

---

## 1. When to Use Lambda vs ECS/EKS
* **Use Lambda** for event-driven jobs, cron scripts, webhooks, and spiky low-to-medium traffic (<15 min runtime).
* **Use ECS/EKS** for steady 24/7 high-RPS APIs, WebSockets, heavy ML, or long-running processes.

---

## 2. How Does It Work?
1. **Runtimes & Containers:** Supports Python, Node.js, Go/Rust (`provided.al2023` — super fast!), Java, or OCI container images up to 10 GB.
2. **Cold Starts & Graviton:** Run on **`arm64` (Graviton)** for ~20% lower cost & better performance; keep deployment zips small and initialize SDK/DB clients *outside* the handler for warm reuse.
3. **Reliability:** Configure **SQS Dead-Letter Queues (DLQ)**, `reserved_concurrent_executions` (prevent downstream DB meltdowns!), and **RDS Proxy** if connecting to Postgres/MySQL.

---

## 3. How It Is Used in Real-World Production Apps
* **Platform Automation:** Almost every mature AWS org uses small Python/boto3 Lambdas triggered by EventBridge/Config to enforce tags, rotate keys, and report Slack alerts.

---

## 4. What Is the Cost?
* **1M requests + 400k GB-s/mo Always Free**; scales strictly with usage.
