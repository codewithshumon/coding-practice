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

5. **Propose & Write Separate Topic Q&A Files (`cloud-service/QnA/`) — Ask Permission First:**
   - Base Q&A directory: `/mnt/D/coding-practice/platform-engineer/cloud-service/QnA/<provider>/` (e.g., `QnA/aws/`, `QnA/azure/`, `QnA/gcp/`, `QnA/cloudflare/`).
   - **Ask Permission BEFORE Writing Q&A Files:** Whenever we work on any new service, feature, or topic (unless the user explicitly says `skip QnA`), **first show the exact proposed question(s) and target file name(s) to the user and ask for their permission** before generating answers or creating/updating any Q&A file.
   - **Separate File Per Topic:** Keep distinct services/features in separate kebab-case topic files (e.g., `application-load-balancer-qna.md`, `target-groups-and-health-checks-qna.md`, `launch-templates-and-auto-scaling-qna.md`) rather than bundling unrelated topics into one file. Only append `## Q<N>: ...` to an existing file if the new question belongs strictly to that exact same topic.
   - **Required Pattern (matching `waf-and-edge-security-qna.md`):**
     1. **`### Short Summary`**
     2. **`### Detailed Explanation`** containing:
        - `#### 1. Easy Mental Model`
        - `#### 2. How It Works Under the Hood`
        - `#### 3. Explaining Everything We Configured`
        - `#### 4. How It Is Used in Real-World Production`
     3. **`### Common Gotchas & Interview Takeaways`**
   - After writing the approved Q&A file(s), link to them in chat and update `/mnt/D/coding-practice/GEMINI.md` + this file's index.

---

## 2. Project Memory & Current Progress

* **Application Context:** VoiceSeek (`acoscale/voiceseek`) — Go Dialer (`:8080`), NestJS API + Socket.IO (`:4000`), Next.js Frontend + BFF (`:3000`), PostgreSQL, Valkey/Redis.
* **AWS Environment:** Region `us-east-2` (Ohio), Account ID `043699392309`, Target Domain `voiceseek.shumon.site`.
* **Learning Tracks & Order:**
  1. **ECS Fargate (`COMPLETED`):** `/mnt/D/coding-practice/platform-engineer/cloud-service/work-on/aws/fargate/voiceseek-complete-aws-devops-runbook.md`
  2. **Traditional EC2 Without Docker (`COMPLETED — Torn Down Cleanly`):** `/mnt/D/coding-practice/platform-engineer/cloud-service/work-on/aws/ec2/voiceseek-ec2-complete-runbook.md`
  3. **Amazon EKS + Jenkins (`IN PROGRESS — Phase 1: Console + CLI, then Teardown, then Phase 2: Terraform IaC`):** `/mnt/D/coding-practice/platform-engineer/cloud-service/work-on/aws/eks/README.md` (`12` step folders, `33` mini-steps; Jenkins replaces CodePipeline)
* **Topic Q&A Knowledge Base (`/mnt/D/coding-practice/platform-engineer/cloud-service/QnA/aws/` — 41 Topic Files):**
  * `vpc-and-subnets-qna.md` (`Q1`–`Q12`), `s3-object-storage-qna.md` (`Q1`–`Q2`), `security-groups-and-network-acls-qna.md` (`Q1`–`Q2`), `waf-and-edge-security-qna.md` (`Q1`), `iam-kms-and-secrets-qna.md` (`Q1`–`Q3`), `secrets-manager-qna.md` (`Q1`), `rds-and-rds-proxy-qna.md` (`Q1`), `elasticache-valkey-and-redis-qna.md` (`Q1`–`Q2`), `golden-ami-packer-and-graviton-qna.md` (`Q1`), `ssm-session-manager-zero-ssh-qna.md` (`Q1`), `ec2-deployment-and-ci-cd-architecture-qna.md` (`Q1`–`Q4`), `codepipeline-codebuild-and-codeconnections-qna.md` (`Q1`), `asg-instance-refresh-and-zero-downtime-deploy-qna.md` (`Q1`), `observability-logging-and-nginx-qna.md` (`Q1`), `cloudwatch-log-debugging-and-db-seeding-qna.md` (`Q1`), `acm-ssl-certificates-qna.md` (`Q1`), `application-load-balancer-qna.md` (`Q1`), `target-groups-and-health-checks-qna.md` (`Q1`), `launch-templates-and-auto-scaling-qna.md` (`Q1`), `parameter-store-service-discovery-and-tmpfs-qna.md` (`Q1`), `dns-cutover-and-production-troubleshooting-qna.md` (`Q1`), `aws-budgets-and-sns-billing-alerts-qna.md` (`Q1`), `terraform-state-locking-and-version-pinning-qna.md` (`Q1`), `terraform-providers-aliases-and-data-sources-qna.md` (`Q1`), `terraform-variables-secrets-and-tfvars-qna.md` (`Q1`), `terraform-vpc-for-each-and-endpoints-qna.md` (`Q1`), `terraform-iam-kms-and-secrets-hygiene-qna.md` (`Q1`), `terraform-s3-rds-and-elasticache-qna.md` (`Q1`), `terraform-alb-launch-templates-and-asg-qna.md` (`Q1`), `terraform-codepipeline-budgets-and-outputs-qna.md` (`Q1`), `aws-cli-preflight-and-prerequisite-checks-qna.md` (`Q1`–`Q5`), `packer-reusable-hcl-and-plugin-init-qna.md` (`Q1`–`Q2`), `terraform-tfvars-and-cli-credential-export-qna.md` (`Q1`–`Q4`), `terraform-import-for-each-and-kms-alias-qna.md` (`Q1`–`Q4`), `aws-cli-credential-process-and-session-refresh-qna.md` (`Q1`–`Q5`), `terraform-targeted-bootstrap-and-plan-files-qna.md` (`Q1`–`Q3`), `aws-secrets-manager-recovery-window-and-subnet-group-cleanup-qna.md` (`Q1`–`Q3`), `aws-rds-free-plan-backup-and-performance-insights-qna.md` (`Q1`–`Q3`), `aws-codebuild-log-debugging-and-kms-arn-scoping-qna.md` (`Q1`–`Q3`), `aws-iam-role-cleanup-and-delete-conflict-qna.md` (`Q1`–`Q3`), `aws-terraform-complete-teardown-and-cleanup-qna.md` (`Q1`–`Q5`)
* **EC2 Track Summary (`Steps 1–10 COMPLETED`):**
  * **Status:** Built live end-to-end (`https://voiceseek.shumon.site` + `/health`) and cleanly torn down (`VPC`, `Endpoints`, `NAT`, `EIP`, `ALBs`, `ASGs`, `WAF`, `RDS`, `ElastiCache`, `AMI/Snapshots`, `S3`, `Secrets Manager` deleted; `KMS` pending 7-day deletion `$0.00/mo`).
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
    * AWS WAFv2 Protection Pack (Web ACL): `voiceseek-prod-waf` (`id: befcee68-76e3-4db6-802f-4...`, Regional `us-east-2`, 5 rules: `CommonRuleSet`, `SQLiRuleSet`, `KnownBadInputsRuleSet`, `AmazonIpReputationList`, `voiceseek-rate-limit-1500` excluding `/webhooks/`, `1,129 WCU`, ALB association pending Step 7)
    * Customer-Managed KMS Key: `alias/voiceseek-prod-kms` (`keyId: 2c0f4c51-bd14-4da7-8aa7-e2cd8542cbb9`, `arn:aws:kms:us-east-2:043699392309:key/2c0f4c51-bd14-4da7-8aa7-e2cd8542cbb9`, Symmetric, Single-Region `us-east-2`, Automatic 365-day rotation `Enabled`)
    * Frontend EC2 IAM Role: `voiceseek-frontend-ec2-role` (`arn:aws:iam::043699392309:role/voiceseek-frontend-ec2-role`, `AmazonSSMManagedInstanceCore` + `CloudWatchAgentServerPolicy` + `voiceseek-frontend-deploy-and-kms-policy`, ZERO Secrets Manager access)
    * Backend EC2 IAM Role: `voiceseek-backend-ec2-role` (`arn:aws:iam::043699392309:role/voiceseek-backend-ec2-role`, `AmazonSSMManagedInstanceCore` + `CloudWatchAgentServerPolicy` + `voiceseek-backend-secrets-deploy-kms-policy`)
    * Dialer EC2 IAM Role: `voiceseek-dialer-ec2-role` (`arn:aws:iam::043699392309:role/voiceseek-dialer-ec2-role`, `AmazonSSMManagedInstanceCore` + `CloudWatchAgentServerPolicy` + `voiceseek-dialer-secrets-deploy-kms-policy`, NO JWT secret / NO media delete)
    * Secrets Manager (`us-east-2`, KMS `voiceseek-prod-kms`): `voiceseek/prod/jwt`, `voiceseek/prod/telephony`, `voiceseek/prod/db` (`Credentials for Amazon RDS database` linked to `voiceseek-prod-db`)
    * SSM Parameter Store (`us-east-2`, `Standard` `String` `$0.00`): `/voiceseek/prod/cors-origin`, `/voiceseek/prod/dialer-concurrency`, `/voiceseek/prod/frontend/api-url`, `/voiceseek/prod/log-level`
    * Media S3 Bucket: `voiceseek-prod-media-043699392309` (`us-east-2`, Block Public Access `ON`, Versioning `Enabled`, `SSE-KMS` `voiceseek-prod-kms`, `Bucket Key = Enabled`, Lifecycle `voiceseek-media-cost-optimization` `Enabled`, Server Access Logging `Enabled` → `voiceseek-prod-vpc-flow-logs-043699392309/s3-access-logs/media/`)
    * Deploy Artifacts S3 Bucket: `voiceseek-prod-deploy-artifacts-043699392309` (`us-east-2`, Block Public Access `ON`, Versioning `Enabled`, `SSE-KMS` `voiceseek-prod-kms`, `Bucket Key = Enabled`, Lifecycle `voiceseek-expire-old-deploy-builds` 30d noncurrent retain 5)
    * RDS DB Subnet Group: `voiceseek-prod-db-subnet-group` (`vpc-0fcfda76ad0940eec`, `2a`/`2b`/`2c` Data Subnets `10.0.160.0/21`, `168.0/21`, `176.0/21`, `$0.00`)
    * ElastiCache Subnet Group: `voiceseek-prod-cache-subnet-group` (`vpc-0fcfda76ad0940eec`, `2a`/`2b`/`2c` Data Subnets `10.0.160.0/21`, `168.0/21`, `176.0/21`, `$0.00`)
    * Amazon RDS PostgreSQL: `voiceseek-prod-db` (`Available` at `voiceseek-prod-db.cza4eywc87wm.us-east-2.rds.amazonaws.com:5432`, `us-east-2a`, `PostgreSQL 16`, `db.t4g.micro`, Single-AZ on AWS Free Plan, `20 GiB gp3` autoscaling `1000 GiB`, `voiceseek-prod-db-subnet-group`, `voiceseek-db-sg`, `Public access: Disabled`, `IAM Authentication: Enabled`, `voiceseek-prod-kms`, `Initial DB: voiceseek`, `Backup retention: 0` Free Plan limit, `Deletion protection: Enabled`)
    * Amazon RDS Proxy (`4.5`): `SKIPPED (Free Plan Limitation)` — Free Plan returned *"This feature isn't available with free plan accounts."* Architecture seamlessly falls back to direct TLS connection to `voiceseek-prod-db` because `voiceseek-db-sg` (`sg-0b9cabe5954c8ba2b`) already allows `5432` from `voiceseek-backend-sg` & `voiceseek-dialer-sg`.
    * Amazon ElastiCache (`voiceseek-prod-redis`): `Available` at `master.voiceseek-prod-redis.x4dexy.use2.cache.amazonaws.com:6379` (`Valkey 9.1.0`, `Node-based cluster`, `Cluster mode: Disabled`, `cache.t4g.micro`, `0` replicas, `voiceseek-prod-cache-subnet-group`, `voiceseek-db-sg`, `SSE-KMS` `voiceseek-prod-kms`, `Encryption in transit: Required`, `Backup: 1 day`, `Standard monitoring`)
    * Packer Builder IAM Role: `voiceseek-packer-builder-role` (`arn:aws:iam::043699392309:role/voiceseek-packer-builder-role`, Instance Profile `arn:aws:iam::043699392309:instance-profile/voiceseek-packer-builder-role`, `AmazonSSMManagedInstanceCore` only, `Tier = cicd`)
    * Packer Builder Security Group: `voiceseek-packer-sg` (`sg-05fa5430d66cce900`, `vpc-0fcfda76ad0940eec`, `0` Inbound rules, `1` Outbound All traffic, `Tier = cicd`)
    * VoiceSeek Golden AMI: `ami-096aab03fcd2eeab9` (`voiceseek-prod-base-v1-1796843065`, `Available`, Ubuntu 24.04 ARM64, Node.js `22.24.0`, Nginx, AWS CLI v2, CloudWatch Agent, KMS `voiceseek-prod-kms`, built via SSM Session Manager with 0 open SSH ports)
    * Native EC2 Runtime Bundle (`deploy/ec2/` + `buildspec.yml`): `fetch-secrets.sh` (IMDSv2 + RAM-only `/run/voiceseek/*.env` on `tmpfs`), 4 `systemd` units, 2 Nginx configs (`:3000`→`:3001`, `:4000`→`:4001`), `amazon-cloudwatch-agent.json`, `bootstrap-instance.sh` (`<tier>/bundle.tar.gz`), `buildspec.yml` (CodeBuild ARM64 + Go `1.26.8` + KMS S3 upload)
    * AWS CodeConnections (`GitHub`): `voiceseek-github-conn` (`Available`, `arn:aws:codeconnections:us-east-2:043699392309:connection/c59a3675-249b-4e79-9e25-d07c1c5dbbbe`, scoped strictly to `acoscale/voiceseek`)
    * AWS CodeBuild Project (`voiceseek-prod-build`): `Created` (`ARM64` `aws/codebuild/amazonlinux-aarch64-standard:3.0`, `EC2` `2 vCPUs, 4 GiB`, `GitHub` via `voiceseek-github-conn` on `main`, webhook unchecked, `Use a buildspec file`, `No artifacts`, Service Role `arn:aws:iam::043699392309:role/service-role/voiceseek-codebuild-role` with inline policy `voiceseek-codebuild-s3-kms-write`)
    * AWS CodePipeline (`voiceseek-prod-pipeline`): `Succeeded` (`V2`, `Superseded`, `Custom location` `voiceseek-prod-deploy-artifacts-043699392309` + `voiceseek-prod-kms`, Service Role `voiceseek-codepipeline-role` with inline `voiceseek-codepipeline-kms-access`; first live execution `8665c789` built `fc6cdf60` in `5m 16s`)
    * Frontend ALB Target Group (`voiceseek-frontend-tg`): `Created` (`Instances`, `HTTP:3000`, `vpc-0fcfda76ad0940eec`, health check `/`, `2/2`, `5s/15s`, `200`, `Deregistration delay = 30s`)
    * Backend ALB Target Group (`voiceseek-backend-tg`): `Created` (`arn:aws:elasticloadbalancing:us-east-2:043699392309:targetgroup/voiceseek-backend-tg/f6a1b65af464cf2c`, `Instances`, `HTTP:4000`, `vpc-0fcfda76ad0940eec`, health check `/health`, `2/2`, `5s/15s`, `200`, `Deregistration delay = 30s`, `Stickiness = lb_cookie 1 day`)
    * Dialer ALB Target Group (`voiceseek-dialer-tg`): `Created` (`Instances`, `HTTP:8080`, `vpc-0fcfda76ad0940eec`, health check `/health`, `2/2`, `5s/15s`, `200`, `Deregistration delay = 30s`)
    * Frontend Launch Template (`voiceseek-frontend-lt`): `Created` (`lt-08e120b4ed216a2a8`, `v1`, `ami-096aab03fcd2eeab9`, `t4g.micro`, `voiceseek-frontend-sg`, `voiceseek-frontend-ec2-role`, `IMDSv2 V2 only`, `hop=1`, `Allow tags in metadata = Enable`, `Role=frontend`, User-Data S3 bootstrap, `$0.00`)
    * Backend Launch Template (`voiceseek-backend-lt`): `Created` (`lt-036f48c8aa0b1db03`, `v1`, `ami-096aab03fcd2eeab9`, `t4g.micro`, `voiceseek-backend-sg`, `voiceseek-backend-ec2-role`, `IMDSv2 V2 only`, `hop=1`, `Allow tags in metadata = Enable`, `Role=backend`, User-Data S3 bootstrap, `$0.00`)
    * Dialer Launch Template (`voiceseek-dialer-lt`): `Created` (`lt-03c31f07b1ae17f2c`, `v1`, `ami-096aab03fcd2eeab9`, `t4g.micro`, `voiceseek-dialer-sg`, `voiceseek-dialer-ec2-role`, `IMDSv2 V2 only`, `hop=1`, `Allow tags in metadata = Enable`, `Role=dialer`, User-Data S3 bootstrap, `$0.00`)
    * Internal Dialer ALB (`voiceseek-dialer-internal-alb`): `Active` (`arn:aws:elasticloadbalancing:us-east-2:043699392309:loadbalancer/app/voiceseek-dialer-internal-alb/aa3954f8ce7036a8`, `Internal`, `internal-voiceseek-dialer-internal-alb-612972291.us-east-2.elb.amazonaws.com`, `HTTP:8080 → voiceseek-dialer-tg`, `Private App 2a/2b/2c`, `sg-0be08d107addfaed4`, SSM `/voiceseek/prod/dialer-url` saved `Standard`)
    * ACM Wildcard SSL Certificate (`shumon.site` / `*.shumon.site`): `Issued` (`arn:aws:acm:us-east-2:043699392309:certificate/e6fc8712-45f4-45dc-8948-db01464c5246`, RSA 2048, DNS validated, covers `voiceseek.shumon.site`)
    * Public ALB (`voiceseek-prod-alb`): `Created` (`Internet-facing`, `Public 2a/2b/2c`, `sg-06c3439b0bb22f5bf`, `HTTPS:443` + `HTTP:80 → 301 HTTPS`, `ELBSecurityPolicy-TLS13-1-2-2021-06`, `shumon.site` ACM cert, `voiceseek-prod-waf`, rule Priority `10` `/api/v1/*|/webhooks/*|/socket.io/*|/health → voiceseek-backend-tg`, default `→ voiceseek-frontend-tg`)
    * Dialer Auto Scaling Group (`voiceseek-dialer-asg`): `Created` & **`Healthy`** (`voiceseek-dialer-lt`, `Private App 2a/2b/2c`, `voiceseek-dialer-tg`, `EC2+ELB` health check, `300s` grace, `1/1/3`, CPU `60%`; `i-08896ee9a578d4e42`)
    * Backend Auto Scaling Group (`voiceseek-backend-asg`): `Created` & **`Healthy`** (`voiceseek-backend-lt`, `Private App 2a/2b/2c`, `voiceseek-backend-tg`, `EC2+ELB` health check, `300s` grace, `1/1/3`, CPU `60%`; `i-0888d166b115092f6`; `prisma db push` synced RDS schema; RDS CA bundle + quoted `DATABASE_URL` pushed in `0bc9f48`)
    * Frontend Auto Scaling Group (`voiceseek-frontend-asg`): `Created` & **`Healthy`** (`voiceseek-frontend-lt`, `Private App 2a/2b/2c`, `voiceseek-frontend-tg`, `EC2+ELB` health check, `300s` grace, `1/1/3`, CPU `60%`; `i-0a1de0a972478f471`; SSM `/voiceseek/prod/frontend/api-url` = `https://voiceseek.shumon.site`)
  * **Completed Sub-Step Files:**
    * **Step 1 (`COMPLETED`):** `ec2/step-01-multi-az-vpc/` (`01-create-base-vpc.md` through `15-enable-vpc-flow-logs.md`)
    * **Step 2 (`COMPLETED`):** `ec2/step-02-security-groups-waf/` (`01-create-alb-security-group.md` through `14-add-waf-rate-limit-and-create.md`)
    * **Step 3 (`COMPLETED`):** `ec2/step-03-iam-kms-secrets/` (`01-create-kms-key.md` through `07-create-ssm-parameters.md`)
    * **Step 4 (`COMPLETED`):** `ec2/step-04-managed-data-tier/` (`01-create-media-s3-bucket.md` through `11-create-elasticache-valkey.md`)
    * **Step 5 (`COMPLETED`):** `ec2/step-05-golden-ami-packer/` (`01-create-packer-builder-iam-role.md` through `04-verify-golden-ami-and-cleanup.md`)
    * **Step 6 (`COMPLETED`):** `ec2/step-06-native-runtime/` (`01-runtime-architecture-and-tmpfs-secrets.md` through `06-create-codepipeline.md`; all 3 ARM64 bundles verified in `s3://voiceseek-prod-deploy-artifacts-043699392309`)
    * **Step 7 (`COMPLETED`):** `ec2/step-07-alb-launch-templates-asg/` (`01-create-frontend-target-group.md` through `12-create-frontend-asg.md`)
    * **Step 8 (`COMPLETED`):** `ec2/step-08-dns-verification/` (`01-update-cname-and-verify.md`; Namecheap CNAME `voiceseek.shumon.site` → `voiceseek-prod-alb-19195851.us-east-2.elb.amazonaws.com`, `HTTP/2 200` verified live on `/` and `/health` with `db/redis/dialer` connected, `HTTP:80 → 301 HTTPS:443`)
    * **Step 9 (`COMPLETED`):** `ec2/step-09-ci-cd-auto-deploy/` (`01-add-asg-refresh-iam-policy.md` through `03-add-deploy-stage-to-codepipeline.md`; `voiceseek-prod-deploy`, `deploy/ec2/buildspec-deploy.yml`, Stage 3 wired; CloudWatch log groups verified live)
    * **Step 10 (`COMPLETED`):** `ec2/step-10-cost-control-teardown/` (`01-teardown-checklist.md`; all metered EC2-track resources torn down cleanly, KMS key `Pending deletion` at `$0.00/mo`)
  * **Post-Teardown & Next Track Status:**
    1. **Full Account Teardown (`$0.00/hr` Verified):** All `156` Terraform resources (`VPC`, `NAT`, `Endpoints`, `ALBs`, `ASGs`, `WAF`, `RDS`, `Valkey`, `S3`, `Secrets`, `SSM`, `IAM`, `CodeBuild`, `CodePipeline`, `Budget`/`SNS`), Golden AMI + Snapshot, `7` CW Log Groups, and `7` local IAM policies deleted (`KMS` pending 7-day deletion `$0.00/mo`; `$0.00` `shumon.site` ACM cert & `AVAILABLE` `voiceseek-github-conn` kept for reuse).
    2. **Terraform IaC Blueprint (`infra/`, `$0.00` local code):** `COMPLETED` & **Live-Tested End-to-End** (`T1`–`T7` written, synced in both `voiceseek/infra/` and `ec2/infra/`, built & deployed live via CodePipeline, then cleanly destroyed).
    3. **Start Track 3: Amazon EKS (`eks/`):** **NEXT** *(First re-create `$0.00` AWS Monthly Billing Budget + SNS alert, then EKS Cluster, CloudWatch Alarms & Ingress/CDN)*
