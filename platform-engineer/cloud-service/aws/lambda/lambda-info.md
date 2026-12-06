# AWS Lambda (Serverless Functions)

## Short Summary (TL;DR)
* **What it is:** AWS's event-driven **serverless compute** service—you upload code (Python, Node.js, Go, or a container image) and AWS runs it on demand with zero servers, clusters, or OS patching to manage.
* **How it works:** Triggered by events (S3 upload, SQS message, API Gateway HTTP request, EventBridge cron schedule, CloudWatch Logs); AWS spins up an isolated Firecracker microVM, runs your handler (up to **15 minutes** max), and scales from 0 to thousands of concurrent executions automatically.
* **Real-world production use:** DevOps automation & glue code (RDS Secrets Manager rotation, S3 image thumbnailing, Slack alert formatters, scheduled cost-cleanup scripts stopping `dev` EC2s at night) and spiky webhook/API handlers.
* **Cost:** **Pay only per millisecond of execution—`$0` when idle!** Permanent **Always-Free Tier of 1 million requests + 400,000 GB-seconds/month**, then `$0.20` per 1 million requests + `$0.0000166667` per GB-second.

---

## 1. What Is AWS Lambda?
**AWS Lambda** lets you run small, stateless functions in response to events without provisioning EC2 instances or EKS Pods. You only configure memory (128 MB to 10 GB; CPU scales proportionally with memory) and a timeout (up to 15 minutes).

---

## 2. How Does It Work?
1. **Trigger:** An event arrives (e.g., `s3:ObjectCreated:Put`, SQS batch, EventBridge cron `rate(1 day)`, or API Gateway).
2. **Firecracker MicroVM:** If no warm execution environment exists, AWS starts one in ~100–500 ms (**cold start**; Go/Python/Node are fast, Java/.NET are slower unless using SnapStart).
3. **IAM Execution Role:** Lambda assumes an IAM Role to access S3, RDS, or Secrets Manager securely.
4. **Scale to Zero:** When no events arrive, Lambda scales to 0 and costs `$0`.

---

## 3. How It Is Used in Real-World Production Apps
* **Platform / FinOps Automation:** EventBridge triggers a Python Lambda at 8 PM to stop non-prod EC2/RDS instances, saving 60%+ on dev cloud bills.
* **Secrets Manager Auto-Rotation:** Built-in Lambda rotates RDS PostgreSQL passwords every 30 days.
* **S3 Event Processing:** User uploads an avatar to S3 $\rightarrow$ S3 triggers Lambda $\rightarrow$ Lambda resizes/strips EXIF metadata and writes back to S3.
* **When NOT to use Lambda:** Long-running jobs (>15 min), steady high-throughput APIs (EKS/EC2 is cheaper at sustained 24/7 load), or heavy stateful WebSocket servers.

---

## 4. What Is the Cost?
* **Always-Free Tier (Permanent):** **1,000,000 requests/month** + **400,000 GB-seconds/month** of compute.
* **After Free Tier:**
  * Requests: **`$0.20` per 1 million** requests.
  * Duration: **`$0.0000166667` per GB-second** (e.g., 512 MB for 200 ms × 10M calls ≈ `~$18/mo`; **ARM64 / Graviton2** Lambdas are **20% cheaper**!).
* **Hidden cost tip:** Putting Lambda inside a VPC used to be slow/costly, now ENIs are shared; just watch NAT Gateway fees if VPC Lambdas call external internet APIs.
