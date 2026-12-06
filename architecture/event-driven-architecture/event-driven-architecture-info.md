# Event-Driven Architecture (EDA, Outbox, Saga & Idempotency)

## Short Summary (TL;DR)
* **What it is:** An architecture where services communicate via **immutable domain events** (`OrderPlaced`, `PaymentSucceeded`, `CallEnded`) over message brokers (**Kafka, RabbitMQ, SQS/SNS, Pub/Sub**) instead of brittle synchronous HTTP chains.
* **How it works:** Producers emit events without knowing who consumes them; **Transactional Outbox** guarantees DB + event atomicity; **Idempotency Keys** prevent duplicate processing; **Saga Pattern** handles multi-service rollbacks; **DLQs** isolate poison messages.
* **Real-world production use:** E-commerce checkouts (Bazrin: order $\rightarrow$ inventory $\rightarrow$ PDF invoice $\rightarrow$ email/SMS), webhook ingestion (Stripe/bKash/Twilio), and high-throughput analytics pipelines.
* **Cost:** Broker compute only (Kafka/RabbitMQ on K8s = compute cost; **SQS/SNS/Pub/Sub** = `$0` idle, `~$0.40/million` requests).

---

## 1. Key Production Patterns Every Senior Engineer Uses
1. **Transactional Outbox Pattern:** Never do `await db.save(order); await kafka.publish(event)` directly (if Kafka fails after DB commit, data is inconsistent!). Instead, save the event in an `outbox` table in the **same DB transaction**, and a worker/Debezium publishes it reliably.
2. **Idempotency Keys:** Payment webhooks and retries *will* deliver duplicates ("at-least-once delivery"). Store `idempotency_key` in Redis/Postgres (`UNIQUE`) so processing the same event twice never double-charges a user!
3. **Saga Pattern (Choreography or Orchestration):** Replaces distributed 2-Phase Commit across microservices using compensating actions (e.g., if `PaymentFailed`, emit event to `ReleaseInventory`).

---

## 2. How It Is Used in Real-World Production Apps
* **Decoupled Resilience:** If the PDF/Email service goes down for 10 minutes, orders keep succeeding (`202 Accepted`) and messages queue safely in SQS/RabbitMQ until workers recover.

---

## 3. What Is the Cost?
* **Architecture Pattern:** `$0`; **Managed Serverless Queues (SQS/SNS/Pub/Sub):** Free tier + pennies per million events.
