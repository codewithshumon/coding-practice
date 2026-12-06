# Microservices Architecture

## Short Summary (TL;DR)
* **What it is:** An architectural style that structures an application as a collection of **small, independently deployable services** modeled around business domains (e.g., `auth`, `orders`, `dialer`, `billing`), rather than one giant monolith.
* **How it works:** Each service owns its own **codebase, runtime (Node/Python/Go), and private database/schema**—communicating synchronously over **REST / gRPC** and asynchronously over **Message Queues / Event Buses (RabbitMQ, Kafka, SQS, Pub/Sub)** behind an **API Gateway / Ingress**.
* **Real-world production use:** Lets teams scale hot services independently (e.g., scale `go-api` dialer to 10 Pods while `python-api` stays at 2), pick the best language per job, and deploy/roll back services without redeploying the entire platform.
* **Cost:** Higher operational/infra overhead than a modular monolith (needs Kubernetes/ECS, Ingress, Observability/OpenTelemetry, CI/CD per service)—only worth it when team size, scale, or polyglot needs justify it.

---

## 1. What Are Microservices?
**Microservices** trade simple single-process function calls for network boundaries, giving independent scaling, fault isolation, and polyglot flexibility—at the cost of distributed-systems complexity.

---

## 2. How Does It Work?
1. **Database-per-Service:** Services never reach directly into another service's SQL tables—they call its API or consume its domain events.
2. **Resilience Patterns:** **Timeouts**, **Retries with Exponential Backoff + Jitter**, **Circuit Breakers**, **Idempotency Keys**, and **Dead-Letter Queues (DLQ)**.
3. **Observability:** Centralized JSON logs (`Loki`), metrics (`Prometheus`), and distributed tracing (`OpenTelemetry`) are mandatory.

---

## 3. How It Is Used in Real-World Production Apps
* **Polyglot Edge Architecture:** Next.js frontend $\rightarrow$ NGINX/ALB Ingress $\rightarrow$ NestJS (`backend`), Go (`dialer-service` / WebSockets), Python (`FastAPI` AI/ML) $\rightarrow$ PostgreSQL + Redis + Kafka/SQS.

---

## 4. What Is the Cost?
* **Architecture Pattern:** `$0`, **but** running 5–20 microservices requires Kubernetes/ECS, Load Balancers, Observability, and DevOps automation (start with a **Modular Monolith** for small 1–3 person teams, split when bottlenecks appear).
