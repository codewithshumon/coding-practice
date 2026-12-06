# KEDA (Kubernetes Event-Driven Autoscaling)

## Short Summary (TL;DR)
* **What it is:** A CNCF Graduated **Kubernetes event-driven autoscaler** that extends standard HPA to scale Pods (including **scale-to-zero!**) based on **queue depth, lag, or business metrics** instead of just CPU/RAM.
* **How it works:** You create a `ScaledObject` (for Deployments) or `ScaledJob` pointing to any of 60+ **Scalers** (AWS SQS, Kafka lag, RabbitMQ, Redis, Prometheus, Azure Service Bus, GCP Pub/Sub); KEDA polls the scaler and drives Kubernetes HPA automatically.
* **Real-world production use:** Scales background worker Pods (`python-api` / `go-api` consumers) from `0` $\rightarrow$ `20` Pods when SQS/RabbitMQ/Kafka messages spike, and back to `0` when the queue is empty.
* **Cost:** **`$0.00` (100% Free & Open Source, CNCF Graduated)**; saves significant cloud compute by scaling idle worker Pods to zero.

---

## 1. What Is KEDA?
Standard Kubernetes **HPA** only scales on CPU/memory (and cannot scale below `1` replica easily). **KEDA** scales on real event backlogs (e.g., *"1,000 unread messages in RabbitMQ/SQS"*) and supports scaling to `0`.

---

## 2. How Does It Work?
1. **`ScaledObject`:** Targets a `Deployment` (`minReplicaCount: 0`, `maxReplicaCount: 20`) with a trigger (e.g., `aws-sqs-queue`, `queueLength: "10"`).
2. **Activation & Scaling:** When queue depth > 0, KEDA wakes the Deployment from `0` $\rightarrow$ `1`, then hands off fine-grained scaling (`1` $\rightarrow$ `20`) to Kubernetes HPA.

---

## 3. How It Is Used in Real-World Production Apps
* **Async Microservices & FinOps:** Pairs with **Karpenter / Spot Nodes** so heavy PDF/video/AI worker queues burst onto cheap Spot nodes and scale back to `$0` when idle.

---

## 4. What Is the Cost?
* **KEDA:** **`$0.00` (Free & Open Source)**.
