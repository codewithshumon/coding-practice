# AWS ECS (Elastic Container Service)

## Short Summary (TL;DR)
* **What it is:** AWS's native, opinionated **container orchestration service**—runs Docker/OCI containers at scale without needing to learn or manage Kubernetes (`EKS`).
* **How it works:** You define a **Task Definition** (image, CPU/RAM, ports, IAM Role, Secrets), create an **ECS Service** (desired count, ALB target group, Auto Scaling), and run Tasks on either **AWS Fargate** (serverless, zero EC2s) or **EC2** capacity.
* **Real-world production use:** Widely used by startups and mid-size/enterprise teams that want production microservices, ALB routing, Secrets Manager injection, and rolling/Blue-Green deploys **without Kubernetes operational overhead**.
* **Cost:** **ECS Control Plane is `$0.00` (100% Free!)**—unlike EKS (`$73/mo`), you only pay for the underlying **Fargate vCPU/RAM** (`~$0.04048/vCPU-hr` + `~$0.004445/GB-hr`) or **EC2 instances**.

---

## 1. What Is ECS (vs. EKS)?
**Amazon Elastic Container Service (ECS)** is AWS's own container orchestrator.
* **Choose ECS** when your team is all-in on AWS and wants simpler operations, native IAM/ALB/CloudWatch integration, and `$0` control-plane fees.
* **Choose EKS** when you need Kubernetes ecosystem tools (Helm, Argo CD, Karpenter, multi-cloud portability, CRDs).

---

## 2. How Does It Work?
1. **Task Definition:** JSON blueprint (similar to a Kubernetes Pod spec) specifying ECR image, `cpu`/`memory`, `portMappings`, `executionRoleArn` (pulls ECR + Secrets Manager), and `taskRoleArn` (app permissions like S3).
2. **Launch Types:**
   * **AWS Fargate (Serverless):** AWS manages all servers—you just pay per running Task's vCPU/RAM.
   * **EC2 Capacity Providers:** ECS manages Auto Scaling Groups of EC2 instances (cheaper at steady high scale or with Spot/GPUs).
3. **ECS Service + ALB:** Keeps desired task count running across multiple AZs, registers Task IPs with an ALB Target Group, and performs zero-downtime rolling or **CodeDeploy Blue/Green** deployments.

---

## 3. How It Is Used in Real-World Production Apps
* **Production Microservices on Fargate:** `node-api`, `python-api`, and `go-api` run as ECS Services behind one ALB with **Fargate Spot** (`~70%` cheaper) for non-critical workers and standard Fargate for APIs.
* **Scheduled / Batch Tasks:** Run database migrations (`alembic upgrade` / `prisma migrate`) as one-off `ecs run-task` jobs in CI/CD before deploying the new API version.
* **Production Best Practices:**
  * Enable **ECS Exec** (via SSM) instead of SSH for emergency container debugging.
  * Use **Circuit Breaker** (`deployment_circuit_breaker { enable = true, rollback = true }`) so failed deployments automatically roll back.

---

## 4. What Is the Cost?
* **ECS Control Plane:** **`$0.00` (Free)** (saves `$73/mo` per cluster compared to EKS!).
* **Fargate Pricing (`us-east-1`):**
  * `$0.04048` per vCPU-hour + `$0.004445` per GB-hour (e.g., 0.5 vCPU + 1 GB RAM 24/7 ≈ `~$18/month`).
  * **Fargate Spot:** Up to **~70% cheaper**.
  * **ARM64 / Graviton Fargate:** **~20% cheaper**.
* **EC2 Mode:** Standard EC2 pricing (On-Demand / Savings Plans / Spot).
