# VoiceSeek Production AWS DevOps Architecture & Step-by-Step Runbook

**Region:** US East (Ohio) — `us-east-2`  
**AWS Account ID:** `043699392309`  
**Application Stack:** Go (Real-Time Dialer & WebSockets), NestJS (Core API & Messaging), Next.js (Dashboard), PostgreSQL (RDS), Valkey/Redis (ElastiCache)  
**Architecture Style:** Multi-AZ Private VPC + Application Load Balancer (ALB) + Amazon ECS Fargate (Serverless Containers)

---

## Overall Progress Tracker (6 of 9 Steps Completed)

| Step | Phase | Sub-Parts | Status |
| :--- | :--- | :--- | :--- |
| **Step 1** | Production VPC & Networking | 4 parts | **COMPLETED** |
| **Step 2** | Security Groups (Chained Firewalls) | 3 parts | **COMPLETED** |
| **Step 3** | Managed Database (RDS) & Cache (Valkey/Redis) | 4 parts | **COMPLETED** |
| **Step 4** | Amazon ECR (Private Docker Registries) | 3 parts | **COMPLETED** |
| **Step 5** | Amazon ECS Cluster (Fargate) | 1 part | **COMPLETED** |
| **Step 6** | Target Groups & Application Load Balancer (ALB) | 3 parts | **COMPLETED** |
| **Step 7** | ECS Task Definitions (Container Blueprints) | 3 parts | **NEXT** |
| **Step 8** | ECS Services (Running & Auto-Scaling Containers) | 3 parts | **PENDING** |
| **Step 9** | Push Real Docker Images, Secrets & GitHub Actions CI/CD | 4 parts | **PENDING** |

---

## Part I: Completed Steps (Steps 1 – 6)

### Step 1: Production VPC & Networking (`COMPLETED`)
**Goal:** Build an isolated virtual data center across 2 Availability Zones (`us-east-2a`, `us-east-2b`) so public traffic only hits the Load Balancer while containers and databases stay hidden in private subnets.

* **Part 1.1 — VPC Creation:**
  * Created **`voiceseek-prod-vpc`** (`vpc-02958f65d3751865e`) with CIDR `10.0.0.0/16`, DNS hostnames enabled, and DNS resolution enabled.
* **Part 1.2 — Public & Private Subnets (2 AZs):**
  * **Public Subnets (Internet-facing):**
    * `voiceseek-prod-subnet-public1-us-east-2a` (`10.0.0.0/20`)
    * `voiceseek-prod-subnet-public2-us-east-2b` (`10.0.16.0/20`)
  * **Private Subnets (Isolated backend & DB tier):**
    * `voiceseek-prod-subnet-private1-us-east-2a` (`10.0.128.0/20`)
    * `voiceseek-prod-subnet-private2-us-east-2b` (`10.0.144.0/20`)
* **Part 1.3 — Internet Gateway & NAT Gateway:**
  * Attached **Internet Gateway (`igw`)** to public subnets for incoming ALB traffic.
  * Provisioned **1 Zonal NAT Gateway** in `us-east-2a` so private ECS containers can make outbound calls (ECR image pulls, Twilio/Telnyx SIP, OpenAI/Deepgram APIs) without exposing public IPs.
* **Part 1.4 — VPC Gateway Endpoint:**
  * Created **S3 Gateway Endpoint** so Docker layer downloads and S3 call recordings bypass the paid NAT Gateway for free.

---

### Step 2: Chained Security Groups / Firewalls (`COMPLETED`)
**Goal:** Enforce zero-trust network segmentation where each tier only accepts traffic from the tier directly in front of it.

* **Part 2.1 — Load Balancer Security Group (`voiceseek-alb-sg` / `sg-0010ae04badf03135`):**
  * **Inbound:** `HTTP (80)` and `HTTPS (443)` from `0.0.0.0/0` (Anywhere-IPv4).
  * **Outbound:** All traffic (`0.0.0.0/0`).
* **Part 2.2 — ECS Container Security Group (`voiceseek-ecs-sg` / `sg-0ea479876ab34dd77`):**
  * **Inbound:** `All TCP` **ONLY** from Source **`voiceseek-alb-sg` (`sg-0010ae04badf03135`)**.
  * **Outbound:** All traffic (`0.0.0.0/0`).
* **Part 2.3 — Database & Cache Security Group (`voiceseek-db-sg`):**
  * **Inbound Rule 1:** `PostgreSQL (5432)` **ONLY** from Source **`voiceseek-ecs-sg` (`sg-0ea479876ab34dd77`)**.
  * **Inbound Rule 2:** `Custom TCP (6379)` **ONLY** from Source **`voiceseek-ecs-sg` (`sg-0ea479876ab34dd77`)**.
  * **Outbound:** All traffic (`0.0.0.0/0`).

---

### Step 3: Managed Database (RDS) & Cache (ElastiCache Valkey/Redis) (`COMPLETED`)
**Goal:** Deploy production PostgreSQL and Redis/Valkey inside private subnets with zero public internet exposure.

* **Part 3.1 — RDS DB Subnet Group:**
  * Created **`voiceseek-db-subnet-group`** inside `voiceseek-prod-vpc` using **only** the 2 private subnets (`10.0.128.0/20` and `10.0.144.0/20`).
* **Part 3.2 — RDS PostgreSQL Instance:**
  * Launched **`voiceseek-prod-db`** (`PostgreSQL 18.3-R2`, `db.t4g.micro`, `20 GiB gp2` storage, initial database name `voiceseek`).
  * Master username `postgres` with password securely stored in **AWS Secrets Manager**.
  * `Public access: No`, attached to **`voiceseek-db-sg`**.
* **Part 3.3 — ElastiCache Subnet Group:**
  * Created **`voiceseek-redis-subnet-group`** inside `voiceseek-prod-vpc` using **only** the 2 private subnets.
* **Part 3.4 — ElastiCache Valkey (Redis-compatible) Cluster:**
  * Launched **`voiceseek-prod-redis`** (`Valkey`, `Cluster mode: Disabled`, `cache.t4g.micro`, `0` replicas, Encryption in-transit & at-rest enabled, attached to **`voiceseek-db-sg`**).

---

### Step 4: Amazon ECR Private Docker Registries (`COMPLETED`)
**Goal:** Create private container registries to store versioned Docker images for each microservice.

* **Part 4.1:** Created private repository **`voiceseek-go`** (`://amazonaws.com`)
* **Part 4.2:** Created private repository **`voiceseek-nestjs`** (`://amazonaws.com`)
* **Part 4.3:** Created private repository **`voiceseek-nextjs`** (`://amazonaws.com`)
  *(Note: Create `voiceseek-python` later when ready to deploy Python AI workers.)*

---

### Step 5: Amazon ECS Cluster (`COMPLETED`)
**Goal:** Create the serverless container orchestration control plane.

* **Part 5.1:** Created **`voiceseek-prod-cluster`** in `us-east-2` configured with **`AWS Fargate only`** (serverless micro-VMs, $0 cluster fee, Container Insights turned off to save metrics costs).

---

### Step 6: Target Groups & Application Load Balancer (ALB) (`COMPLETED`)
**Goal:** Create a single internet-facing entry point (`://amazonaws.com`) that routes traffic by URL path to each microservice.

* **Part 6.1 — Created 3 IP-Based Target Groups in `voiceseek-prod-vpc`:**
  * **`voiceseek-go-tg`** (`IP addresses`, `HTTP:8080`, health check `/`)
  * **`voiceseek-nestjs-tg`** (`IP addresses`, `HTTP:3000`, health check `/`)
  * **`voiceseek-nextjs-tg`** (`IP addresses`, `HTTP:3000`, health check `/`)
* **Part 6.2 — Created Internet-Facing ALB (`voiceseek-prod-alb`):**
  * Placed in both **Public Subnets** (`us-east-2a` and `us-east-2b`), protected by **`voiceseek-alb-sg`**.
* **Part 6.3 — Configured Listener `HTTP:80` Path-Based Routing Rules:**
  * **Priority `10` (`nestjs-api-route`):** `Path = /api/*` → Forward to **`voiceseek-nestjs-tg`**
  * **Priority `20` (`go-ws-route`):** `Path = /ws/*` → Forward to **`voiceseek-go-tg`**
  * **Last (`Default`):** All other paths (`/`, `/dashboard`, etc.) → Forward to **`voiceseek-nextjs-tg`**

---

## Part II: Remaining Steps to Complete (Steps 7 – 9)

### Step 7: Create ECS Task Definitions (`NEXT — 3 Parts`)
**Goal:** Define the container blueprint (CPU, RAM, Docker image URI, container port, and CloudWatch logging) for each microservice.

* **Part 7.1 — Go Task Definition (`voiceseek-go-task`):**
  * Launch type: `AWS Fargate` | `0.25 vCPU` / `0.5 GB` RAM.
  * Image URI: `public.ecr.aws/nginx/nginx:alpine` (initial test) → later swap to `voiceseek-go:latest` from ECR.
  * Container port: `80` (for Nginx test) → `8080` (for real Go app).
* **Part 7.2 — NestJS Task Definition (`voiceseek-nestjs-task`):**
  * Launch type: `AWS Fargate` | `0.5 vCPU` / `1 GB` RAM.
  * Image URI: `public.ecr.aws/nginx/nginx:alpine` (initial test) → later swap to `voiceseek-nestjs:latest` from ECR.
  * Container port: `80` (for Nginx test) → `3000` (for real NestJS app).
* **Part 7.3 — Next.js Task Definition (`voiceseek-nextjs-task`):**
  * Launch type: `AWS Fargate` | `0.5 vCPU` / `1 GB` RAM.
  * Image URI: `public.ecr.aws/nginx/nginx:alpine` (initial test) → later swap to `voiceseek-nextjs:latest` from ECR.
  * Container port: `80` (for Nginx test) → `3000` (for real Next.js app).

---

### Step 8: Create ECS Services (`PENDING — 3 Parts`)
**Goal:** Run the Task Definitions inside `voiceseek-prod-cluster`, place containers in your Private Subnets, and link them to your ALB Target Groups.

* **Part 8.1 — Deploy `voiceseek-go-service`:**
  * Cluster: `voiceseek-prod-cluster` | Compute: `Fargate` | Desired tasks: `1` (or `2` for Multi-AZ HA).
  * Networking: `voiceseek-prod-vpc` → **Private Subnets ONLY** (`private1` & `private2`), `Public IP: Turned off`, Security Group: **`voiceseek-ecs-sg`**.
  * Load Balancing: Attach to **`voiceseek-go-tg`**.
* **Part 8.2 — Deploy `voiceseek-nestjs-service`:**
  * Same Private Subnet + `voiceseek-ecs-sg` configuration → Attach to **`voiceseek-nestjs-tg`**.
* **Part 8.3 — Deploy `voiceseek-nextjs-service`:**
  * Same Private Subnet + `voiceseek-ecs-sg` configuration → Attach to **`voiceseek-nextjs-tg`**.
  * **Verification:** Open `http://://amazonaws.com` in your browser and confirm all 3 Target Groups show **`Healthy`**.

---

### Step 9: Production Readiness, Real Code Push & CI/CD (`PENDING — 4 Parts`)
**Goal:** Replace test images with your real code, inject database/Redis secrets securely, enable HTTPS, and automate deployments.

* **Part 9.1 — Configure Secrets & Environment Variables:**
  * Inject `DATABASE_URL` (from AWS Secrets Manager RDS secret) and `REDIS_URL` (`rediss://<valkey-endpoint>:6379`) directly into ECS Task Definitions via IAM `ecsTaskExecutionRole`.
* **Part 9.2 — Push Real Docker Images to ECR:**
  * Build `--platform linux/amd64` images for Go, NestJS, and Next.js, push to ECR, update container ports (`8080`, `3000`, `3000`), and trigger rolling deployments.
* **Part 9.3 — Custom Domain & HTTPS (SSL/TLS):**

