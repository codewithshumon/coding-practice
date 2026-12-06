# Azure Service Bus (& Event Grid)

## Short Summary (TL;DR)
* **What it is:** Azure's enterprise **message broker** supporting both **Queues** (1-to-1, like **AWS SQS**) and **Topics/Subscriptions** (pub/sub 1-to-many, like **AWS SNS**), with FIFO sessions, Dead-Letter Queues (DLQ), and duplicate detection. *(Paired with **Event Grid** for lightweight Azure resource events like AWS EventBridge.)*
* **How it works:** Producers (`node-api`) send messages to a Queue or Topic; Service Bus stores them durably and delivers them to consumers (`python-api` / Azure Functions) with peek-lock retries and automatic DLQ handling.
* **Real-world production use:** Decouples slow async jobs (emails, PDF generation, payment webhooks, billing events) from fast APIs, and drives **KEDA autoscaling** in AKS from `0` $\rightarrow$ `N` workers based on queue depth.
* **Cost:** **Basic Tier:** `$0.05` per million operations (Queues only, `$0` idle); **Standard Tier:** `~$10/month` base (13M ops included, Topics + Queues); **Premium Tier (VNet Private Link + dedicated capacity):** starts at `~$677/month`.

---

## 1. What Is Azure Service Bus?
**Azure Service Bus** is an AMQP/HTTPS enterprise messaging service that replaces self-hosted RabbitMQ for most Azure teams, offering both Queues and Pub/Sub Topics in one service.

---

## 2. How Does It Work?
1. **Peek-Lock Delivery:** Consumer locks a message while processing; if it crashes, the lock expires and another Pod retries it.
2. **Dead-Letter Subqueue (DLQ):** Every Queue/Subscription has a built-in DLQ for messages that fail `MaxDeliveryCount` (e.g., 5 retries).
3. **KEDA Integration:** AKS KEDA scaler watches Service Bus queue length and scales worker Pods automatically.

---

## 3. How It Is Used in Real-World Production Apps
* **Async Microservices + AKS KEDA:** `node-api` drops jobs onto Service Bus and returns `202 Accepted` immediately; `python-api` KEDA workers drain the queue.
* **Standard vs. Premium:** Most startups use **Standard (`~$10/mo`)**; regulated enterprises needing **Private Endpoints (VNet isolation)** use **Premium**.

---

## 4. What Is the Cost?
* **Basic (Queues only, no Topics):** `$0.05` per million operations (`$0` base).
* **Standard (Queues + Topics + DLQ):** **`~$10/month`** (includes 12.5M operations; `$0.80` per extra million).
* **Premium (Private Link, Zone Redundant, Dedicated CPU):** **`~$677/month`** per Messaging Unit.
