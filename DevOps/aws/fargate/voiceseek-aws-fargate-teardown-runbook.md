# VoiceSeek AWS ECS Fargate Complete Manual Teardown Runbook

**Region:** US East (Ohio) — `us-east-2`  
**AWS Account ID:** `043699392309`  
**Purpose:** Complete step-by-step, dependency-safe manual deletion of every AWS & DNS resource created for the VoiceSeek ECS Fargate setup (Steps 1–10) to bring ongoing AWS charges down to **$0.00/month** before transitioning to EC2.

> **Important Rule — Deletion Order Matters:**  
> Always delete compute/load balancers/databases **before** deleting the NAT Gateway, Elastic IP, Subnet Groups, and VPC. AWS blocks parent deletions while child network interfaces (ENIs) or associations still exist.

---

## Master Teardown Tracker

| Step | Phase | Sub-Parts | Cost Impact | Status |
| :--- | :--- | :--- | :--- | :--- |
| **Step 1** | Delete ECS Services & Cluster | 2 sub-parts (1.1 – 1.2) | Stops Fargate vCPU/RAM hourly billing | **DELETED** |
| **Step 2** | Delete ALB & Target Groups | 2 sub-parts (2.1 – 2.2) | Stops ALB hourly + LCU billing | **DELETED** |
| **Step 3** | Delete ElastiCache & RDS Instances | 2 sub-parts (3.1 – 3.2) | Stops cache & database instance/storage billing | **DELETED** |
| **Step 4** | Delete NAT Gateway & Release Elastic IP | 2 sub-parts (4.1 – 4.2) | Stops ~$32/mo NAT Gateway & ~$3.65/mo idle EIP billing | **DELETED** |
| **Step 5** | Delete Subnet Groups & Custom VPC | 2 sub-parts (5.1 – 5.2) | Cleans up subnets, IGW, S3 endpoint, route tables & SGs | **DELETED** |
| **Step 6** | Delete ECR Repositories | 1 sub-part (6.1) | Stops Docker image storage fees (~$0.10/GB/mo) | **DELETED** |
| **Step 7** | Delete Secrets Manager Secret & CloudWatch Logs | 2 sub-parts (7.1 – 7.2) | Stops $0.40/mo secret & log storage fees | **DELETED** |
| **Step 8** | Deregister & Delete ECS Task Definitions | 2 sub-parts (8.1 – 8.2) | Tidy-up ($0 resource) | **DELETED** |
| **Step 9** | Clean Up IAM CI/CD User & Roles | 2 sub-parts (9.1 – 9.2) | Security hygiene ($0 resource) | **OPTIONAL / CHECKED** |
| **Step 10** | Clean Up DNS (Namecheap), ACM & GitHub Workflow | 3 sub-parts (10.1 – 10.3) | Prevents dangling DNS & failed CI runs | **FINAL CHECKLIST** |

---

## Step-by-Step Manual Deletion Process

### Step 1: Delete ECS Services & ECS Cluster (`DELETED`)
**Goal:** Stop all running Fargate containers first so they release their ENIs inside the private subnets and detach from ALB target groups.

* **Sub-part 1.1 — Delete All 3 ECS Services:**
  1. Open **AWS Console** (region: **US East (Ohio) `us-east-2`**) → **Elastic Container Service (ECS)** → **Clusters** → **`voiceseek-prod-cluster`**.
  2. Open the **Services** tab and delete each service one by one:
     * **`voiceseek-go-service`**
     * **`voiceseek-nestjs-service`**
     * **`voiceseek-nextjs-service`**
  3. For each service: click into the service → click **Delete service** (top right) → enable **Force delete** (if shown) → type **`delete`** → click **Delete**.
  4. Wait ~30 seconds and refresh until **Services (0)** shows empty.
* **Sub-part 1.2 — Delete the ECS Cluster:**
  1. On **`voiceseek-prod-cluster`**, click **Delete cluster** (top right).
  2. Confirm deletion until **Clusters (0)** shows `No clusters`.

---

### Step 2: Delete Application Load Balancer & Target Groups (`DELETED`)
**Goal:** Remove the internet-facing ALB (and its HTTP/HTTPS listeners) and free up its ENIs in the public subnets.

* **Sub-part 2.1 — Delete Application Load Balancer (`voiceseek-prod-alb`):**
  1. Search **`Load Balancers`** in the top AWS search bar (`Alt+S`) → click **Load Balancers** *(under EC2 Features)*.
  2. Select **`voiceseek-prod-alb`** → click **Actions** → **Delete load balancer** → type **`confirm`** → click **Delete**.
  3. Wait until the table shows `No load balancers`.
* **Sub-part 2.2 — Delete All 3 Target Groups:**
  1. In the EC2 left sidebar under **Load Balancing**, click **Target Groups**.
  2. Select all 3 target groups:
     * **`voiceseek-go-tg`**
     * **`voiceseek-nestjs-tg`**
     * **`voiceseek-nextjs-tg`**
  3. Click **Actions** → **Delete** → **Yes, delete** until `No target groups` is shown.

---

### Step 3: Delete ElastiCache (Valkey) & RDS PostgreSQL (`DELETED`)
**Goal:** Tear down the managed cache and relational database without leaving paid snapshots or automated backups behind.

* **Sub-part 3.1 — Delete ElastiCache Valkey Cache (`voiceseek-prod-redis`):**
  1. Search **`ElastiCache`** (`Alt+S`) → open **ElastiCache**.
  2. In the left sidebar under **Resources**, click **Valkey caches**.
  3. Select **`voiceseek-prod-redis`** → click **Actions** → **Delete**.
  4. Choose **No** for creating a final backup → confirm **Delete**. *(Status changes to `Deleting` and finishes in ~3–5 minutes.)*
* **Sub-part 3.2 — Delete RDS PostgreSQL Instance (`voiceseek-prod-db`):**
  1. Search **`RDS`** (`Alt+S`) → open **Aurora and RDS** → **Databases**.
  2. Select **`voiceseek-prod-db`** → click **Actions** → **Delete**.
  3. **Important cost-saving checkboxes:**
     * **Uncheck** *Create final snapshot?*
     * **Uncheck** *Retain automated backups* (if shown)
     * **Check** *I acknowledge that upon instance deletion, automated backups... will no longer be available.*
  4. Type **`delete me`** → click **Delete**. *(Status changes to `Deleting` and finishes in ~3–5 minutes.)*

---

### Step 4: Delete NAT Gateway & Release Elastic IP (`DELETED`)
**Goal:** Eliminate the two biggest idle networking charges (~$32/month for NAT Gateway + ~$3.65/month for an unattached Elastic IP).

* **Sub-part 4.1 — Delete NAT Gateway:**
  1. Search **`NAT Gateways`** (`Alt+S`) → open **NAT gateways** *(under VPC)*.
  2. Select **`voiceseek-prod-nat-public1-us-east-2a`** (`nat-00f8e5aee813e62c5`) → click **Actions** → **Delete NAT gateway** → type **`delete`** → click **Delete**.
  3. Wait **1–2 minutes** and click refresh (`↻`) until State transitions from **`Deleting`** to **`Deleted`**.
* **Sub-part 4.2 — Release Elastic IP (`voiceseek-prod-eip-us-east-2a`):**
  > **Gotcha:** Releasing the Elastic IP fails with `Cannot be released with association IDs` while the NAT Gateway is still `Deleting`. Wait until NAT Gateway State is **`Deleted`**, then refresh **Elastic IPs**.
  1. In the VPC left sidebar, click **Elastic IPs** and click refresh (`↻`).
  2. Select **`voiceseek-prod-eip-us-east-2a`** (`18.226.189.44` / `eipalloc-01a36928aac16f62f`).
  3. Click **Actions** → **Release Elastic IP addresses** → click **Release** until `No Elastic IP addresses found in this Region` appears.

---

### Step 5: Delete DB/Cache Subnet Groups & Custom VPC (`DELETED`)
**Goal:** Remove subnet groups holding subnet references, then delete `voiceseek-prod-vpc` (which removes all 4 VoiceSeek subnets, route tables, Internet Gateway, S3 VPC Gateway Endpoint, and custom Security Groups together).

* **Sub-part 5.1 — Delete ElastiCache & RDS Subnet Groups:**
  *(Wait until `voiceseek-prod-redis` and `voiceseek-prod-db` finish deleting first.)*
  1. Open **ElastiCache → Subnet groups** → select **`voiceseek-redis-subnet-group`** → click **Delete**.
  2. Open **RDS → Subnet groups** → select **`voiceseek-db-subnet-group`** → click **Delete**.
* **Sub-part 5.2 — Delete `voiceseek-prod-vpc` (`vpc-02958f65d3751865e`):**
  > **Do NOT delete the AWS Default VPC (`vpc-0c080b001109cbbe6`) or its 3 default subnets.** They cost `$0` and are needed for standard EC2 launches.
  1. Search **`VPC`** (`Alt+S`) → left sidebar **Your VPCs**.
  2. Select **`voiceseek-prod-vpc`** (`vpc-02958f65d3751865e`) → click **Actions** → **Delete VPC** → type **`delete`** → click **Delete**.
  3. AWS automatically deletes all attached VoiceSeek resources in one pass:
     * Subnets: `voiceseek-prod-subnet-public1-us-east-2a`, `public2-us-east-2b`, `private1-us-east-2a`, `private2-us-east-2b`
     * Internet Gateway (`igw`) & Route Tables
     * S3 VPC Gateway Endpoint
     * Custom Security Groups: `voiceseek-alb-sg` (`sg-0010ae04badf03135`), `voiceseek-ecs-sg` (`sg-0ea479876ab34dd77`), `voiceseek-db-sg` (`sg-09c273e2593bd5784`)
  4. Verify **Your VPCs (1)** shows only the Default VPC (`vpc-0c080b001109cbbe6`) and **Subnets (3)** shows only its 3 default subnets.

---

### Step 6: Delete Amazon ECR Repositories (`DELETED`)
**Goal:** Delete all stored Docker images and repositories to stop S3-backed ECR storage billing.

* **Sub-part 6.1 — Delete All 3 Private ECR Repositories:**
  1. Search **`ECR`** (`Alt+S`) → **Elastic Container Registry** → **Repositories**.
  2. Delete each repository (check **Force delete** if prompted since pushed images are inside):
     * **`voiceseek-go`**
     * **`voiceseek-nestjs`**
     * **`voiceseek-nextjs`**
  3. Confirm **Private repositories** shows `No repositories were found`.

---

### Step 7: Delete Secrets Manager Secret & CloudWatch Log Groups (`DELETED`)
**Goal:** Remove custom secrets ($0.40/secret/mo) and stored container logs.

* **Sub-part 7.1 — Delete Custom Secret (`voiceseek/prod/app`):**
  1. Search **`Secrets Manager`** (`Alt+S`) → **Secrets**.
  2. Click **`voiceseek/prod/app`** → **Actions** → **Delete secret** → keep the minimum waiting period (**7 days**) → **Schedule deletion**.
  3. *(Note: The RDS-managed secret `rds!db-24b0044f-7b03-414d-a06b-1bc8050058ce` is automatically cleaned up by AWS when the RDS instance finishes deletion.)*
* **Sub-part 7.2 — Delete CloudWatch Log Groups:**
  1. Search **`CloudWatch`** (`Alt+S`) → left sidebar **Logs → Log management** *(Log groups)*.
  2. Select all 3 log groups:
     * `/ecs/voiceseek-go-task`
     * `/ecs/voiceseek-nestjs-task`
     * `/ecs/voiceseek-nextjs-task`
  3. Click **Actions** → **Delete log group(s)** → confirm until **Log groups (0)** shows empty.

---

### Step 8: Deregister & Delete ECS Task Definitions (`DELETED`)
**Goal:** Clear all revisions from the ECS Task Definitions list (`$0` resource).

* **Sub-part 8.1 — Deregister All Active Revisions:**
  1. Open **ECS → Task definitions**.
  2. Click into each task definition family (`voiceseek-go-task`, `voiceseek-nestjs-task`, `voiceseek-nextjs-task`).
  3. Select all revisions → click **Actions** → **Deregister**. *(Note: `Delete` is disabled until revisions are deregistered to `INACTIVE` first.)*
* **Sub-part 8.2 — Delete All Inactive Revisions:**
  1. Inside each task definition family, switch **Filter status** from `Active` to **`Inactive`**.
  2. Select all revisions → click **Actions** → **Delete**.
  3. *(Note: AWS does not allow manually deleting an empty `Inactive` family name label once it shows `(0)` revisions; AWS garbage-collects empty family labels automatically at `$0` cost.)*

---

### Step 9: Clean Up IAM CI/CD User & Roles (`OPTIONAL / $0`)
**Goal:** Revoke unused programmatic CI/CD credentials without touching active admin/service roles.

* **Sub-part 9.1 — Delete Programmatic CI/CD IAM User:**
  1. Search **`IAM`** (`Alt+S`) → **IAM users**.
  2. Select **`github-actions-voiceseek`** → click **Delete user** (revokes its `AWS_ACCESS_KEY_ID` / `AWS_SECRET_ACCESS_KEY`).
* **Sub-part 9.2 — Leave AWS Managed Policies & Active Roles Alone:**
  > **Warning:** Do **NOT** delete `AccountFullAccessRole` (your active login role), `AWSManaged...` roles, `AWSServiceRoleFor...` service-linked roles, or `AWS managed` policies.
  * Only **`ecsTaskExecutionRole`** (auto-created in Step 7) was used by Fargate; deleting or keeping it costs `$0`.

---

### Step 10: Clean Up DNS (Namecheap), ACM & GitHub Workflow (`FINAL CHECKLIST`)
**Goal:** Remove dangling DNS records pointing to the deleted ALB and disable the ECS GitHub Actions workflow before pushing EC2 code.

* **Sub-part 10.1 — Namecheap DNS (`shumon.site` → Advanced DNS):**
  * Delete the **`ALIAS Record` (`@`)** and **`CNAME Record` (`voiceseek`)** that pointed to `voiceseek-prod-alb-1014916095.us-east-2.elb.amazonaws.com` so `shumon.site` is clean and ready for your EC2 instance IP.
  * *(If you will use Let's Encrypt / Certbot SSL directly on EC2 instead of an AWS Load Balancer, also delete the `_04431f5d025a0e5bd2a7bf2776fd42d7` validation CNAME.)*
* **Sub-part 10.2 — AWS Certificate Manager (ACM):**
  * Optional (`$0` resource): keep the `shumon.site` / `*.shumon.site` certificate if you plan to attach an ALB later, or delete it in **ACM → Certificates** if using Certbot on EC2.
* **Sub-part 10.3 — GitHub Repository (`.github/workflows/deploy.yml`):**
  * Remove or update `.github/workflows/deploy.yml` in `acoscale/voiceseek` before your next push to `main` so GitHub Actions does not fail trying to push to deleted ECR repos or deploy to the deleted ECS cluster.

---

## Final `$0` Billing Verification Checklist

- [x] **ECS:** `0` Clusters, `0` Services, `0` Active Task Definitions
- [x] **Load Balancing:** `0` Load Balancers, `0` Target Groups
- [x] **Databases & Cache:** `0` RDS DB Instances, `0` ElastiCache Valkey Caches, `0` Subnet Groups *(check **RDS → Snapshots** = `0`)*
- [x] **VPC & Networking:** `0` NAT Gateways (`Deleted`), `0` Elastic IPs, `voiceseek-prod-vpc` deleted *(only Default VPC `vpc-0c080b001109cbbe6` + 3 default subnets retained)*
- [x] **Storage & Logs:** `0` ECR Repositories, `0` CloudWatch Log Groups *(check **EC2 → Volumes / Snapshots** = `0`)*
- [x] **Secrets:** `voiceseek/prod/app` scheduled for deletion
- [x] **Billing Console:** Balance `$0.00` (`$112.98` credits remaining as of teardown)
