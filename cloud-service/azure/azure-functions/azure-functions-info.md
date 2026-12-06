# Azure Functions (Serverless Functions)

## Short Summary (TL;DR)
* **What it is:** Azure's event-driven **serverless compute** service (the Azure equivalent of **AWS Lambda**)—runs small Python, Node.js, C#, or Go/custom handlers on demand with zero servers to manage.
* **How it works:** Triggered by **Bindings & Triggers** (HTTP, Blob Storage upload, Service Bus message, Timer cron); Azure spins up an instance on the **Flex Consumption** or **Consumption** plan and scales automatically.
* **Real-world production use:** FinOps automation (stopping `dev` VMs/AKS at night), Blob upload processing, Service Bus async handlers, and lightweight webhook APIs.
* **Cost:** **Permanent Always-Free grant of 1 million executions + 400,000 GB-seconds/month**; after that **`$0.20` per million executions** + `$0.000016/GB-second`.

---

## 1. What Are Azure Functions?
**Azure Functions** let you run event-driven code without managing VMs or Kubernetes Pods, with native input/output bindings to Blob Storage, Cosmos DB, and Service Bus.

---

## 2. How Does It Work?
1. **Triggers & Bindings:** Declarative integration with Azure events (HTTP, Timer, Blob, Service Bus, Event Grid).
2. **Hosting Plans:**
   * **Flex Consumption / Consumption:** Serverless, pay-per-execution, scales to zero.
   * **Premium (EP1–EP3):** Pre-warmed instances (zero cold starts) + full VNet integration.

---

## 3. How It Is Used in Real-World Production Apps
* **Cloud Automation & Event Glue:** Event Grid triggers an Azure Function on Blob upload or Key Vault secret expiry.
* **Production Best Practices:** Use **Flex Consumption** or **Premium** when VNet private endpoint access (e.g., to private Postgres/Redis) is required.

---

## 4. What Is the Cost?
* **Always-Free Grant:** **1,000,000 requests/month** + **400,000 GB-seconds/month** free.
* **Consumption Plan:** `$0.20` per 1M executions + `$0.000016/GB-s` (requires a tiny Storage Account `~$0.50/mo`).
* **Premium Plan (always-on EP1):** Starts at `~$150/month` (for zero cold starts).
