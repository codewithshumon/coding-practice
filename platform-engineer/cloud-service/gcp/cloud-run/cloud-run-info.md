# Google Cloud Run

## Short Summary (TL;DR)
* **What it is:** GCP's fully managed, **serverless container platform** (the GCP equivalent of **AWS ECS Fargate** / **Azure Container Apps**)—runs any stateless Docker/OCI container over HTTPS with **scale-to-zero** in milliseconds.
* **How it works:** You deploy an image from Artifact Registry; Cloud Run automatically provides an HTTPS URL, TLS cert, load balancing, revisions (Canary traffic splitting), and scales from `0` $\rightarrow$ `1,000+` instances per request concurrency.
* **Real-world production use:** Production REST/GraphQL APIs (`node-api`, `python-api`, `go-api`), webhooks, internal microservices (via Direct VPC Egress to Cloud SQL/Redis), and Cloud Run Jobs for DB migrations.
* **Cost:** **Permanent Always-Free tier of 180,000 vCPU-seconds + 360,000 GiB-seconds + 2 million requests/month**; after that **`$0.000024/vCPU-s` + `$0.0000025/GiB-s` + `$0.40/million requests`** (`$0` when idle!).

---

## 1. What Is Cloud Run?
**Cloud Run** lets you run any language or binary packaged as a Docker container without managing Kubernetes, VMs, or Ingress controllers.

---

## 2. How Does It Work?
1. **Request-Based Billing (Default):** CPU is only billed while handling HTTP requests (`$0` between requests!), or set `min-instances: 1` / instance-based billing for zero cold starts.
2. **Direct VPC Egress:** Connects directly into your GCP VPC at high speed (zero Serverless VPC Connector cost!) to reach private Cloud SQL and Memorystore Redis.
3. **Traffic Splitting:** Shift `5%` of traffic to a new revision for Canary testing before `100%`.

---

## 3. How It Is Used in Real-World Production Apps
* **Fastest Path to Production:** Startups and platform teams run `node-api`, `python-api`, `go-api`, and Next.js on Cloud Run behind **Cloud Load Balancing + Cloud Armor WAF**—getting GKE-like container portability with zero cluster ops.

---

## 4. What Is the Cost?
* **Always-Free Monthly Grant:** **180,000 vCPU-s**, **360,000 GiB-s**, and **2M requests/month** free.
* **Pay-Per-Use (us-central1):** `$0.000024/vCPU-s`, `$0.0000025/GiB-s`, `$0.40/1M requests`.
* **Cloud Run Jobs:** Same per-second pricing for batch/migration tasks.
