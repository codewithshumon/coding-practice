---
description: Project-level rules and persistent memory for AWS EC2, EKS, and Fargate step-by-step production learning and runbook documentation.
---

# AWS Step-by-Step Production Practice Rules & Memory

## 1. Core Execution Rules (Always Active)

1. **Strictly One Mini-Step at a Time:**
   - Walk the user through **only one mini-step / console screen / command at a time**.
   - Stop after each mini-step and wait for the user's screenshot or confirmation before moving to the next one.

2. **Create a Step Folder & Detailed Field Guide for EVERY Step & Sub-Step:**
   - Base AWS practice directory: `/mnt/D/coding-practice/platform-engineer/cloud-service/work-on/aws/` (`ec2/`, `eks/`, `fargate/`).
   - Every time the user works on a step or sub-step in `ec2/`, `eks/`, or `fargate/`:
     1. Create (or reuse) a **step folder** inside the active category folder (e.g., `ec2/step-01-multi-az-vpc/`, `ec2/step-02-security-groups-waf/`, `eks/step-01-eks-vpc/`).
     2. Inside that folder, create a numbered Markdown file for the current sub-step/screen (e.g., `01-create-base-vpc.md`, `02-enable-dns-hostnames.md`).
     3. Document **every single field/setting** on that screen/config (no skipping!) with:
        - **Where to Go in the AWS Console** (exact left-sidebar clicks + `Alt+S` search shortcut).
        - **Quick Reference Table** (Field #, Exact Console/Config Field Name, Value to Put, Cost Impact, Mutability).
        - For **each field**, explicitly provide:
          1. **Exact Field Name** (matching AWS Console / CLI / Terraform / YAML verbatim)
          2. **Exact Value to Put**
          3. **Why We Put That Value** (architectural & production reasoning)
          4. **Everything You Need to Know About This Field** (AWS limits, hidden charges, immutability/gotchas, enterprise alternatives, and interview takeaways)
        - **Verification & Immediate Next Step** section at the bottom.

3. **Real-World Production Depth (Job Preparation Mode):**
   - Never skip or water down real-world production tools/practices even if the VoiceSeek app doesn't strictly require them. Explain and document everything used in real-world production for that category.

4. **Always Include a Short Summary in Chat:**
   - Every time you create or update a step/sub-step guide file, **always include a concise summary directly in your chat response** covering what each field does, why that value is chosen, and the key production/interview gotchas—alongside the exact action for the current mini-step.

5. **Auto-Create / Update Topic Q&A Files (`cloud-service/QnA/`):**
   - Base Q&A directory: `/mnt/D/coding-practice/platform-engineer/cloud-service/QnA/<provider>/` (e.g., `QnA/aws/`, `QnA/azure/`, `QnA/gcp/`, `QnA/cloudflare/`).
   - Whenever the user asks **any question on any topic** (conceptual, architectural, CIDR math, security, troubleshooting, interview "why", etc.):
     1. Identify the topic and map it to a clean kebab-case topic file inside `QnA/<provider>/` (e.g., `vpc-and-subnets-qna.md`, `iam-and-security-qna.md`, `ec2-and-asg-qna.md`, `rds-and-cache-qna.md`, `eks-and-k8s-qna.md`).
     2. **Update the existing topic file** if one already exists for that topic (append a numbered `## Q<N>: ...` section) instead of creating duplicate files; create a new topic file only for a new topic.
     3. Inside each `## Q<N>` entry, include:
        - **`### Short Summary`**
        - **`### Detailed Explanation`** (exact math, rules, examples, CLI/Terraform/Console details)
        - **`### Common Gotchas & Interview Takeaways`**
     4. Also answer clearly in chat and link to the updated Q&A file.

---

## 2. Project Memory & Current Progress

* **Application Context:** VoiceSeek (`acoscale/voiceseek`) — Go Dialer (`:8080`), NestJS API + Socket.IO (`:4000`), Next.js Frontend + BFF (`:3000`), PostgreSQL, Valkey/Redis.
* **AWS Environment:** Region `us-east-2` (Ohio), Account ID `043699392309`, Target Domain `voiceseek.shumon.site`.
* **Learning Tracks & Order:**
  1. **ECS Fargate (`COMPLETED`):** `/mnt/D/coding-practice/platform-engineer/cloud-service/work-on/aws/fargate/voiceseek-complete-aws-devops-runbook.md`
  2. **Traditional EC2 Without Docker (`CURRENT — Active`):** `/mnt/D/coding-practice/platform-engineer/cloud-service/work-on/aws/ec2/voiceseek-ec2-complete-runbook.md`
  3. **Amazon EKS (`NEXT`):** `/mnt/D/coding-practice/platform-engineer/cloud-service/work-on/aws/eks/voiceseek-eks-complete-runbook.md`
* **Topic Q&A Knowledge Base (`/mnt/D/coding-practice/platform-engineer/cloud-service/QnA/aws/`):**
  * `vpc-and-subnets-qna.md` (`Q1`–`Q12`: VPC vs Subnet CIDRs & rules, Why 3 Public Subnets, How to check region AZs, Whether more than 9 subnets are needed, Full 9-subnet mental model & traffic flow, Intuitive `/16`/`/19`/`/20`/`/21` math, How Attach IGW works, How NAT Gateway works, Manual vs Auto Elastic IPs, How Route Tables & LPM work, How Interface Endpoints work, Purpose of the 6 exact Interface Endpoints)
  * `s3-object-storage-qna.md` (`Q1`: What Amazon S3 is, Object vs Block/EBS vs EFS, why we use it in VoiceSeek EC2, and real-world production patterns)
  * `security-groups-and-network-acls-qna.md` (`Q1`–`Q2`: What a Security Group is, stateful ENI-level mechanics, all 7 VoiceSeek chained SGs; What a Network ACL is, stateless rule evaluation, all Data NACL Inbound/Outbound rules & subnet associations, and real-world production uses)
* **Current Position in EC2 Track:**
  * **Step:** `Step 1: Multi-AZ 3-Tier VPC, NAT Gateways & VPC Endpoints` (`ec2/step-01-multi-az-vpc/`)
  * **Created Resources:**
    * `voiceseek-prod-vpc` (`vpc-0fcfda76ad0940eec`, `10.0.0.0/16`, DNS resolution & hostnames `Enabled`)
    * Public Subnets: `voiceseek-prod-public-2a` (`subnet-0a47e53997ce3affb`), `2b` (`subnet-091b511eed594bce3`), `2c` (`subnet-02ec9397a112d427e`)
    * Private App Subnets: `voiceseek-prod-private-app-2a` (`subnet-01c81ad9f5f5ce5e1`), `2b` (`subnet-0ee67bec3187b3304`), `2c` (`subnet-0e410e4e75c97b88c`)
    * Isolated Data Subnets: `voiceseek-prod-data-2a` (`subnet-04dfe9d7b0583d601`), `2b` (`subnet-084636d4c442ee0a0`), `2c` (`subnet-0a2bd369b8b84563d`)
    * Internet Gateway: `voiceseek-prod-igw` (`igw-07e6679a0e64619b9`)
    * NAT Gateway (`2a`): `voiceseek-prod-nat-2a` (`nat-0e79c3e623fe6e538`, Public IP `52.14.31.230` / `eipalloc-038c3c0363a84c410`, Private IP `10.0.11.24`, `Available`)
    * Public Route Table: `voiceseek-prod-public-rt` (`rtb-05388269290649ac0`, `0.0.0.0/0 → igw-07e6679a0e64619b9`, 3 Public Subnets associated)
    * Private App Route Table: `voiceseek-prod-private-app-rt` (`rtb-054d35aedbea1ca39`, `0.0.0.0/0 → nat-0e79c3e623fe6e538`, 3 Private App Subnets associated)
    * Isolated Data Route Table: `voiceseek-prod-data-rt` (`rtb-03a3eed1987bb6c2d`, `10.0.0.0/16 → local` only, 3 Data Subnets associated, 0 unassociated subnets left)
    * S3 Gateway Endpoint: `voiceseek-prod-s3-endpoint` (`vpce-09ce3dd6453d13f73`, `Gateway`, attached to `rtb-054d35aedbea1ca39`, `$0.00`)
    * VPCE Security Group: `voiceseek-vpce-sg` (`sg-0d06c7efc32cf6510`, Inbound `TCP 443` from `10.0.0.0/16`)
    * Interface Endpoints (`Interface`, 3 Private App Subnets, `voiceseek-vpce-sg`, Private DNS `Enabled`):
      * `secretsmanager`: `voiceseek-prod-secretsmanager-vpce` (`vpce-0794b9fa923f859a9`)
      * `ssm`: `voiceseek-prod-ssm-vpce` (`vpce-09174d0dab65eeea7`)
      * `ssmmessages`: `voiceseek-prod-ssmmessages-vpce` (`vpce-095cdde06176f0795`)
      * `ec2messages`: `voiceseek-prod-ec2messages-vpce` (`vpce-03624d62ad9ab59e3`)
      * `logs`: `voiceseek-prod-logs-vpce` (`vpce-080b1223cc5443b0a`)
      * `monitoring`: `voiceseek-prod-monitoring-vpce` (`vpce-037cf390bb6b9f282`)
    * Flow Logs S3 Bucket: `voiceseek-prod-vpc-flow-logs-043699392309` (`arn:aws:s3:::voiceseek-prod-vpc-flow-logs-043699392309`, `us-east-2`, Block Public Access `ON`, `SSE-S3`)
    * VPC Flow Log: `voiceseek-prod-vpc-flow-logs` (`fl-089b4c208b5288c09`, `All` traffic, `1 minute`, `Parquet`, Hive `Enabled`, `Hourly`, `Active`)
    * Public ALB Security Group: `voiceseek-alb-sg` (`sg-06c3439b0bb22f5bf`, Inbound `HTTP 80` + `HTTPS 443` from `0.0.0.0/0`)
    * Frontend EC2 Security Group: `voiceseek-frontend-sg` (`sg-07c9203d516c66299`, Inbound `TCP 3000` from `sg-06c3439b0bb22f5bf`)
    * Backend EC2 Security Group: `voiceseek-backend-sg` (`sg-059f3405bc4294f68`, Inbound `TCP 4000` from `sg-06c3439b0bb22f5bf` & `sg-07c9203d516c66299`)
    * Internal ALB Security Group: `voiceseek-internal-alb-sg` (`sg-0be08d107addfaed4`, Inbound `TCP 8080` from `sg-059f3405bc4294f68`)
    * Dialer EC2 Security Group: `voiceseek-dialer-sg` (`sg-02ae6cbef7145be1c`, Inbound `TCP 8080` from `sg-0be08d107addfaed4`, zero SSH)
    * RDS Proxy Security Group: `voiceseek-rds-proxy-sg` (`sg-02d2b89ba4a2ac1c9`, Inbound `PostgreSQL 5432` from `sg-059f3405bc4294f68` & `sg-02ae6cbef7145be1c`)
    * Database & Cache Security Group: `voiceseek-db-sg` (`sg-0b9cabe5954c8ba2b`, Inbound `PostgreSQL 5432` from `rds-proxy-sg`, `backend-sg`, `dialer-sg`; `Redis 6379` from `backend-sg`, `dialer-sg`)
    * Isolated Data Network ACL: `voiceseek-prod-data-nacl` (`acl-022d71b3c353823e8`, `vpc-0fcfda76ad0940eec`, Inbound `100`–`310` & Outbound `100`–`310` saved, associated with 3 Data Subnets `2a`/`2b`/`2c`)
  * **Completed Sub-Step Files:**
    * **Step 1 (`COMPLETED`):** `ec2/step-01-multi-az-vpc/` (`01-create-base-vpc.md` through `15-enable-vpc-flow-logs.md`)
    * **Step 2 (`IN PROGRESS`):** `ec2/step-02-security-groups-waf/01-create-alb-security-group.md` through `12-create-waf-web-acl-basics.md`
  * **Pending Action:** Sub-parts `2.1` (all 7 SGs) and `2.2` (Data Subnet NACL `acl-022d71b3c353823e8`) COMPLETED. Current mini-step is **Step 2 — Mini-Step 2.3a: Create AWS WAFv2 Web ACL (`voiceseek-prod-waf`, Regional `us-east-2`) — Wizard Step 1** → next: Add 4 AWS Managed Rule Groups (`2.3b`).
