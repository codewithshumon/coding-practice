# Google Cloud Pub/Sub (& Cloud Tasks)

## Short Summary (TL;DR)
* **What it is:** GCP's global, serverless **real-time event messaging & streaming service** (the GCP equivalent of **AWS SNS + SQS** / **Azure Service Bus**)—paired with **Cloud Tasks** for rate-limited HTTP task queues.
* **How it works:** Publishers (`node-api`) send messages to a **Topic**; **Subscriptions** deliver copies to consumers (`Push` over HTTPS to Cloud Run, or `Pull` by GKE worker Pods), with automatic retries, **Ack deadlines**, and **Dead-Letter Topics**.
* **Real-world production use:** Decouples async jobs (emails, billing events, webhooks, video processing), streams logs/analytics to BigQuery, and triggers Cloud Run Functions via Eventarc.
* **Cost:** **First 10 GB/month FREE** (always free); after that **`$40/TiB` (`~$0.04/GB`)** of message data published/delivered (`$0` when idle!).

---

## 1. What Are Pub/Sub & Cloud Tasks?
* **Pub/Sub:** Global pub/sub event bus—one Topic can fan out to multiple Push/Pull Subscriptions (even writing directly to GCS or BigQuery with zero code!).
* **Cloud Tasks:** Explicit HTTP task queue when you need delayed execution (e.g., *"send reminder email in 2 hours"*) or strict rate limits (`max_dispatches_per_second: 10`) so workers don't overwhelm your database.

---

## 2. How Does It Work?
1. **Push Subscription $\rightarrow$ Cloud Run:** Pub/Sub POSTs each message straight to your private Cloud Run service over authenticated OIDC HTTPS—Cloud Run auto-scales to handle the spike and returns `200 OK` to acknowledge!
2. **Dead-Letter Topic:** Messages failing N delivery attempts (`maxDeliveryAttempts: 5`) move automatically to a Dead-Letter Topic for inspection.

---

## 3. How It Is Used in Real-World Production Apps
* **Zero-Boilerplate Serverless Workers:** `node-api` publishes `OrderCreated` to Pub/Sub $\rightarrow$ Pub/Sub Push Subscription invokes `python-api` on Cloud Run $\rightarrow$ zero polling loops needed!

---

## 4. What Is the Cost?
* **Pub/Sub:** First **10 GB/month FREE**, then **`$40/TiB` (`~$0.04/GB`)** (minimum 1 KB per message billed).
* **Cloud Tasks:** First **1 million operations/month FREE**, then `$0.40` per million operations.
