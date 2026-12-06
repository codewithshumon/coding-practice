# Google Cloud Run Functions (formerly Cloud Functions)

## Short Summary (TL;DR)
* **What it is:** GCP's event-driven **serverless functions** platform (the GCP equivalent of **AWS Lambda** / **Azure Functions**)—2nd Gen runs directly on top of **Cloud Run** + **Eventarc**.
* **How it works:** You deploy single-purpose Python, Node.js, or Go functions triggered by HTTP, Cloud Storage uploads, Pub/Sub messages, or Cloud Scheduler crons; GCP scales instances from `0` to `N` automatically.
* **Real-world production use:** FinOps automation (stopping dev VMs/Cloud SQL at night), GCS image/video processing, Pub/Sub alert formatters (Slack/PagerDuty), and lightweight webhooks.
* **Cost:** **Permanent Always-Free tier of 2 million invocations + 400,000 GB-seconds + 200,000 GHz-seconds/month**; after that `$0.40` per million invocations + Cloud Run compute pricing.

---

## 1. What Are Cloud Run Functions?
**Cloud Run Functions** (2nd gen) combine simple function-as-a-service (FaaS) triggers with Cloud Run's underlying container engine (longer 60-min HTTP timeouts, concurrency up to 1,000 requests/instance, and Direct VPC Egress).

---

## 2. How Does It Work?
1. **Eventarc Triggers:** Listens to 90+ GCP events (GCS object created, Pub/Sub topic, Cloud Audit Logs).
2. **Service Account Auth:** Each function runs with a dedicated least-privilege IAM Service Account.

---

## 3. How It Is Used in Real-World Production Apps
* **Cloud Glue & FinOps:** Cloud Scheduler $\rightarrow$ Pub/Sub $\rightarrow$ Cloud Run Function stops non-prod Cloud SQL/GCE instances every evening.

---

## 4. What Is the Cost?
* **Always-Free Monthly Grant:** **2M invocations**, **400,000 GB-s**, **200,000 GHz-s**, and 5 GB egress free.
* **After Free Tier:** `$0.40` per 1M invocations + `$0.000024/vCPU-s` + `$0.0000025/GiB-s`.
