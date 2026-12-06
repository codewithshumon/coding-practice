# VoiceSeek Production AWS DevOps Architecture & Complete Runbook

**Region:** US East (Ohio) — `us-east-2`  
**AWS Account ID:** `043699392309`  
**Organization & Repository:** `https://github.com` (Private)  
**Public ALB URL:** `http://amazonaws.com`  
**Application Stack:** Go (`dialer-service` on port `8080`), NestJS (`backend` on port `3000`), Next.js (`frontend` on port `3000`), PostgreSQL (`RDS`), Valkey/Redis (`ElastiCache`)

---

## Master Architecture & Progress Tracker

| Step | Phase | Sub-Parts | Status |
| :--- | :--- | :--- | :--- |
| **Step 1** | Production VPC & Multi-AZ Networking | 4 sub-parts (1.1 – 1.4) | **COMPLETED** |
| **Step 2** | Chained Zero-Trust Security Groups | 3 sub-parts (2.1 – 2.3) | **COMPLETED** |
| **Step 3** | Managed Database (RDS) & Cache (Valkey/Redis) | 4 sub-parts (3.1 – 3.4) | **COMPLETED** |
| **Step 4** | Amazon ECR Private Docker Registries | 3 sub-parts (4.1 – 4.3) | **COMPLETED** |
| **Step 5** | Amazon ECS Fargate Cluster | 1 sub-part (5.1) | **COMPLETED** |
| **Step 6** | Target Groups & Application Load Balancer (ALB) | 3 sub-parts (6.1 – 6.3) | **COMPLETED** |
| **Step 7** | Initial ECS Task Definitions (Bootstrap Blueprints) | 3 sub-parts (7.1 – 7.3) | **COMPLETED** |
| **Step 8** | ECS Fargate Services in Private Subnets | 3 sub-parts (8.1 – 8.3) | **COMPLETED** |
| **Step 9** | Production Secrets, Real Code, CI/CD & Live Cutover | 5 sub-parts (9.1 – 9.5) | **COMPLETED** |
| **Step 10** | Optional Day-2 Production Polish (SSL, Migrations, Scaling & Cost Controls) | 4 sub-parts (10.1 – 10.4) | **OPTIONAL / REMAINING** |

---

## Part I: Every Step, Part & Sub-Part Completed (Steps 1 – 9)

### Step 1: Production VPC & Multi-AZ Networking (`COMPLETED`)
**Goal:** Build an isolated virtual data center across 2 Availability Zones (`us-east-2a` and `us-east-2b`) so public internet traffic only reaches the Load Balancer while containers, databases, and caches stay completely hidden inside private subnets.

* **Sub-part 1.1 — VPC Creation:**
  * Created **`voiceseek-prod-vpc`** (`vpc-02958f65d3751865e`) in `us-east-2` with IPv4 CIDR block `10.0.0.0/16`, DNS hostnames enabled, and DNS resolution enabled.
* **Sub-part 1.2 — Public & Private Subnets (2 Availability Zones):**
  * **Public Subnets (Internet-facing tier for ALB & NAT Gateway):**
    * `voiceseek-prod-subnet-public1-us-east-2a` (`10.0.0.0/20`)
    * `voiceseek-prod-subnet-public2-us-east-2b` (`10.0.16.0/20`)
  * **Private Subnets (Isolated backend, database, and cache tier):**
    * `voiceseek-prod-subnet-private1-us-east-2a` (`10.0.128.0/20`)
    * `voiceseek-prod-subnet-private2-us-east-2b` (`10.0.144.0/20`)
* **Sub-part 1.3 — Internet Gateway (IGW) & Zonal NAT Gateway:**
  * Attached **Internet Gateway (`igw`)** to public route tables so `voiceseek-prod-alb` can receive external HTTP/HTTPS requests.
  * Provisioned **1 Zonal NAT Gateway** in `us-east-2a` attached to private route tables so private ECS Fargate containers can pull Docker images from ECR and make outbound API/SIP calls (Twilio, Telnyx, OpenAI, Deepgram) without exposing public IP addresses.
* **Sub-part 1.4 — S3 VPC Gateway Endpoint:**
  * Provisioned an **S3 Gateway Endpoint** inside `voiceseek-prod-vpc` so ECR Docker layer downloads and S3 call recordings route over AWS's internal backbone for free instead of incurring NAT Gateway data processing fees.

---

### Step 2: Chained Zero-Trust Security Groups (`COMPLETED`)
**Goal:** Implement strict firewall chaining where each infrastructure tier accepts inbound traffic **only** from the tier directly in front of it.

* **Sub-part 2.1 — Application Load Balancer Security Group (`voiceseek-alb-sg` / `sg-0010ae04badf03135`):**
  * **Inbound Rule 1:** `HTTP (TCP 80)` from `0.0.0.0/0` (Anywhere-IPv4).
  * **Inbound Rule 2:** `HTTPS (TCP 443)` from `0.0.0.0/0` (Anywhere-IPv4).
  * **Outbound:** All traffic (`0.0.0.0/0`).
* **Sub-part 2.2 — ECS Fargate Container Security Group (`voiceseek-ecs-sg` / `sg-0ea479876ab34dd77`):**
  * **Inbound Rule 1:** `All TCP (0–65535)` **ONLY** from Security Group Source **`voiceseek-alb-sg` (`sg-0010ae04badf03135`)**.
  * **Outbound:** All traffic (`0.0.0.0/0`).
* **Sub-part 2.3 — Database & Cache Security Group (`voiceseek-db-sg` / `sg-09c273e2593bd5784`):**
  * **Inbound Rule 1:** `PostgreSQL (TCP 5432)` **ONLY** from Security Group Source **`voiceseek-ecs-sg` (`sg-0ea479876ab34dd77`)**.
  * **Inbound Rule 2:** `Custom TCP (TCP 6379)` **ONLY** from Security Group Source **`voiceseek-ecs-sg` (`sg-0ea479876ab34dd77`)**.
  * **Outbound:** All traffic (`0.0.0.0/0`).

---

### Step 3: Managed PostgreSQL Database (RDS) & Valkey/Redis Cache (ElastiCache) (`COMPLETED`)
**Goal:** Deploy managed relational database and low-latency in-memory cache instances strictly inside private subnets with zero public internet exposure.

* **Sub-part 3.1 — RDS DB Subnet Group:**
  * Created **`voiceseek-db-subnet-group`** inside `voiceseek-prod-vpc` spanning **only** the 2 private subnets (`10.0.128.0/20` and `10.0.144.0/20`).
* **Sub-part 3.2 — RDS PostgreSQL Instance:**
  * Launched **`voiceseek-prod-db`** (`PostgreSQL 18.3-R2`, `db.t4g.micro`, `20 GiB gp2` storage, initial database name `voiceseek`).
  * Master username `postgres` with auto-generated password stored in **AWS Secrets Manager**.
  * Set `Public access: No`, placed in `voiceseek-db-subnet-group`, and protected by **`voiceseek-db-sg`**.
  * **Endpoint:** `https://amazonaws.com`
* **Sub-part 3.3 — ElastiCache Subnet Group:**
  * Created **`voiceseek-redis-subnet-group`** inside `voiceseek-prod-vpc` spanning **only** the 2 private subnets.
* **Sub-part 3.4 — ElastiCache Valkey (Redis-Compatible) Cache:**
  * Launched **`voiceseek-prod-redis`** (`Valkey`, `Cluster mode: Disabled`, `cache.t4g.micro`, `0` replicas, Encryption in-transit & at-rest enabled, protected by **`voiceseek-db-sg`**).
  * **Primary Endpoint:** `https://amazonaws.com` (TLS connection URI: `rediss://https://amazonaws.com`).

---

### Step 4: Amazon ECR Private Docker Registries (`COMPLETED`)
**Goal:** Provision private Docker container registries to store tagged, immutable production builds for each microservice.

* **Sub-part 4.1:** Created private repository **`voiceseek-go`** (`https://amazonaws.com`).
* **Sub-part 4.2:** Created private repository **`voiceseek-nestjs`** (`https://amazonaws.com`).
* **Sub-part 4.3:** Created private repository **`voiceseek-nextjs`** (`https://amazonaws.com`).

---

### Step 5: Amazon ECS Fargate Cluster (`COMPLETED`)
**Goal:** Create a serverless container orchestration cluster with zero EC2 server management overhead.

* **Sub-part 5.1:** Created **`voiceseek-prod-cluster`** in `us-east-2` configured with **`AWS Fargate only`** (serverless micro-VMs, $0 cluster control plane fee, Container Insights disabled to eliminate unnecessary CloudWatch custom metric charges).

---

### Step 6: Target Groups & Application Load Balancer (ALB) (`COMPLETED`)
**Goal:** Build a single internet-facing entry point that routes incoming traffic by URL path across all three microservices.

* **Sub-part 6.1 — Created 3 IP-Based Target Groups inside `voiceseek-prod-vpc`:**
  * **`voiceseek-go-tg`** (`Target type: IP addresses`, `HTTP:8080`, Health check path `/`)
  * **`voiceseek-nestjs-tg`** (`Target type: IP addresses`, `HTTP:3000`, Health check path `/`)
  * **`voiceseek-nextjs-tg`** (`Target type: IP addresses`, `HTTP:3000`, Health check path `/`)
* **Sub-part 6.2 — Created Internet-Facing Application Load Balancer (`voiceseek-prod-alb`):**
  * Deployed across both **Public Subnets** (`us-east-2a` and `us-east-2b`), protected by **`voiceseek-alb-sg` (`sg-0010ae04badf03135`)**.
  * **DNS Name:** `https://amazonaws.com`
* **Sub-part 6.3 — Configured `HTTP:80` Listener Path-Based Routing Rules:**
  * **Priority `10` (`nestjs-api-route`):** Condition `Path = /api/*` → Forward to **`voiceseek-nestjs-tg`**
  * **Priority `20` (`go-ws-route`):** Condition `Path = /ws/*` → Forward to **`voiceseek-go-tg`**
  * **Last (`Default`):** All unmatched paths (`/`, `/dashboard`, etc.) → Forward to **`voiceseek-nextjs-tg`**

---

### Step 7: Initial ECS Task Definitions (`COMPLETED`)
**Goal:** Create initial Fargate Task Definitions and auto-provision the IAM `ecsTaskExecutionRole` using a lightweight bootstrap image (`public.ecr.aws/nginx/nginx:alpine` on port `80`) to validate end-to-end VPC, ALB, and ECS networking before deploying custom code.

* **Sub-part 7.1:** Created **`voiceseek-go-task:1`** (`Linux/X86_64`, `0.25 vCPU`, `0.5 GB` RAM, `ecsTaskExecutionRole`, CloudWatch log group `/ecs/voiceseek-go-task`).
* **Sub-part 7.2:** Created **`voiceseek-nestjs-task:1`** (`Linux/X86_64`, `0.5 vCPU`, `1 GB` RAM, `ecsTaskExecutionRole`, CloudWatch log group `/ecs/voiceseek-nestjs-task`).
* **Sub-part 7.3:** Created **`voiceseek-nextjs-task:1`** (`Linux/X86_64`, `0.5 vCPU`, `1 GB` RAM, `ecsTaskExecutionRole`, CloudWatch log group `/ecs/voiceseek-nextjs-task`).

---

### Step 8: ECS Fargate Services in Private Subnets (`COMPLETED`)
**Goal:** Launch all three microservices as managed ECS Services inside private subnets with rolling deployments and deployment circuit-breaker rollback enabled.

* **Sub-part 8.1 — Deployed `voiceseek-go-service`:**
  * Cluster: `voiceseek-prod-cluster` | Launch type: `FARGATE` | Desired tasks: `1`.
  * Networking: `voiceseek-prod-vpc` → **Private Subnets ONLY** (`private1-us-east-2a` & `private2-us-east-2b`), `Public IP: Turned off`, Security Group: **`voiceseek-ecs-sg`**.
  * Load Balancing: Attached to `voiceseek-prod-alb` (`HTTP:80`) → **`voiceseek-go-tg`**.

* **Sub-part 8.2 — Deployed `voiceseek-nestjs-service`:**
  * Same Private Subnet + `voiceseek-ecs-sg` + `Public IP: Turned off` setup → Attached to `voiceseek-prod-alb` (`HTTP:80`) → **`voiceseek-nestjs-tg`**.
* **Sub-part 8.3 — Deployed `voiceseek-nextjs-service` & Verified Live ALB:**
  * Same Private Subnet + `voiceseek-ecs-sg` + `Public IP: Turned off` setup → Attached to `voiceseek-prod-alb` (`HTTP:80`) → **`voiceseek-nextjs-tg`**.
  * Verified live HTTP routing via `http://amazonaws.com`.

---

### Step 9: Production Secrets, Real Code, CI/CD & Live Cutover (`COMPLETED`)
**Goal:** Wire up Secrets Manager permissions, transition repository to private company org `acoscale/voiceseek`, automate Docker builds via GitHub Actions, inject RDS/Valkey credentials, and cut over all three ECS services to real application ports (`8080`, `3000`, `3000`).

* **Sub-part 9.1 — Retrieved Production Endpoints & Attached IAM Secrets Policy:**
  * Retrieved RDS Master Credentials Secret ARN: `arn:aws:secretsmanager:us-east-2:043699392309:secret:rds!db-24b0044f-7b03-414d-a06b-1bc8050058ce-2GJQ3X`
  * Attached `SecretsManagerReadWrite` managed policy to `ecsTaskExecutionRole` so ECS Fargate injects `DB_USER` and `DB_PASSWORD` at container boot.
* **Sub-part 9.2 — Migrated Codebase to Private Company Organization Repo:**
  * Moved repository from personal account (`codewithshumon/callnow`) to private organization repo `https://github.com`.
* **Sub-part 9.3 — Created CI/CD IAM User & Configured GitHub Actions Pipeline:**
  * Created dedicated programmatic IAM user `github-actions-voiceseek` with `AmazonEC2ContainerRegistryPowerUser` and `AmazonECS_FullAccess`.
  * Stored `AWS_ACCESS_KEY_ID` and `AWS_SECRET_ACCESS_KEY` in `acoscale/voiceseek` GitHub Repository Secrets.
  * Configured `.github/workflows/deploy.yml` to build `./dialer-service`, `./backend`, and `./frontend` on every push to `main`, push images tagged with `${{ github.sha }}` and `latest` to ECR (creating Revision 2), and trigger rolling ECS deployments.
* **Sub-part 9.4 — Created Production Task Definition Revisions (Revision 3) with Real Ports & Secrets:**
  * **`voiceseek-go-task:3`:** Container port `8080`, `PORT=8080`, `DB_HOST=https://amazonaws.com`, `DB_PORT=5432`, `DB_NAME=voiceseek`, `REDIS_URL=rediss://https://amazonaws.com`, and Secrets Manager `ValueFrom` mappings for `DB_USER` and `DB_PASSWORD`.
  * **`voiceseek-nestjs-task:3`:** Container port `3000`, `PORT=3000`, plus identical RDS `DB_*`, `REDIS_URL`, and Secrets Manager `DB_USER`/`DB_PASSWORD` mappings.
  * **`voiceseek-nextjs-task:3`:** Container port `3000`, `PORT=3000`, and `NEXT_PUBLIC_API_URL=http://amazonaws.com`.
* **Sub-part 9.5 — Updated All 3 ECS Services to Revision 3 & Real Ports:**
  * Rebound ALB container mappings on **`voiceseek-go-service`** (`8080:8080` → `voiceseek-go-tg`), **`voiceseek-nestjs-service`** (`3000:3000` → `voiceseek-nestjs-tg`), and **`voiceseek-nextjs-service`** (`3000:3000` → `voiceseek-nextjs-tg`).
  * Verified all 3 services are `Active` and `Running` with real production Docker images.

---

## Part II: What Is Left to Do — Optional Day-2 Production Polish (Step 10)

Your core production cloud infrastructure and CI/CD pipeline are 100% complete and running. Here are the 4 optional Day-2 items remaining when you are ready for public customer traffic:

### Step 10 — Sub-part 10.1: Custom Domain & Free HTTPS (SSL/TLS)

Right now your site runs over plain `http://amazonaws.com`. Before onboarding real users:

1. Open **AWS Certificate Manager (ACM)** in `us-east-2` → request a public SSL certificate for your domain (e.g., `https://voiceseek.com` or `*.voiceseek.com`) and add the `CNAME` validation record in your DNS provider.
2. Open **EC2 → Load Balancers → `voiceseek-prod-alb` → Listeners and rules**:
   * Click **Add listener** → `HTTPS:443`, attach your ACM certificate, and set default action to **`voiceseek-nextjs-tg`**.
   * Recreate the two path rules on `HTTPS:443`: `/api/*` → **`voiceseek-nestjs-tg`** (Priority `10`) and `/ws/*` → **`voiceseek-go-tg`** (Priority `20`).
   * Edit the old `HTTP:80` listener default action to **Redirect to `HTTPS:443`** (status code `301`).
3. Create a DNS **A (Alias)** or **CNAME** record pointing your domain to `https://amazonaws.com`.
4. Update `NEXT_PUBLIC_API_URL` in **`voiceseek-nextjs-task`** to `https://<your-domain>/api` and push `main` so Next.js rebuilds with the HTTPS API URL.

### Step 10 — Sub-part 10.2: Add Third-Party API Secrets & Run Database Migrations

1. **Add App-Specific Secrets (if used by your code):**
   * Store any remaining secrets (such as `JWT_SECRET`, `TWILIO_ACCOUNT_SID`, `TWILIO_AUTH_TOKEN`, `OPENAI_API_KEY`, or `DEEPGRAM_API_KEY`) in **AWS Secrets Manager** and map them into **`voiceseek-go-task`** and **`voiceseek-nestjs-task`**.
2. **Run Initial PostgreSQL Schema Migrations:**
   * Run your Prisma / TypeORM / SQL migrations against **`voiceseek-prod-db`** (either automatically on NestJS container startup or via a one-off ECS Fargate task in your private subnet).

### Step 10 — Sub-part 10.3: Multi-AZ High Availability & Auto Scaling (Before Launch)

1. Currently each ECS service runs `Desired tasks: 1` to minimize compute cost during development.
2. Before launching to production traffic, edit each ECS service (`voiceseek-go-service`, `voiceseek-nestjs-service`, `voiceseek-nextjs-service`) and set:
   * **`Desired tasks: 2`** (ECS automatically places 1 task in `us-east-2a` and 1 task in `us-east-2b` for zero-downtime AZ failover).
   * **Service auto scaling:** Configure target-tracking scaling (e.g., scale between 2 and 6 tasks when average CPU or memory hits 70%).

### Step 10 — Sub-part 10.4: Cost-Saving Controls While Developing

If you want to pause AWS compute/database charges while actively coding locally:

* **Pause ECS Fargate Compute (~$0/hr for containers):** Open each ECS service → Update service → set `Desired tasks` to `0` (set back to `1` whenever you want to test live).
* **Temporarily Stop RDS Database (up to 7 days at a time):** Open RDS → Databases → **`voiceseek-prod-db`** → Actions → **Stop temporarily**.
* *(Note: `voiceseek-prod-alb` and your NAT Gateway accrue small hourly/monthly baseline charges as long as they remain provisioned.)*

---

> If you'd like to do any part of **Step 10** right now (like setting up **HTTPS/SSL**, checking your **CloudWatch logs**, or scaling tasks to **0** while coding), just let me know!