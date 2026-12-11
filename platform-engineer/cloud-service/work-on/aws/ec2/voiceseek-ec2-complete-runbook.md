# VoiceSeek AWS Production Runbook — Traditional EC2 Without Docker (High-Scale / Low-Overhead)

**Category:** Traditional EC2 Without Docker (High-Scale / Low-Overhead Production Architecture)  
**Region:** US East (Ohio) — `us-east-2`  
**AWS Account ID:** `043699392309`  
**Target Domain:** `https://voiceseek.shumon.site` (Route 53 + ACM + CloudFront + ALB)  
**Repository:** `acoscale/voiceseek` (Private GitHub Repo)  
**Application Stack (Native Linux Binaries/Runtimes — Zero Docker Overhead):**
* **Next.js Frontend + BFF** (`systemd` unit `voiceseek-frontend.service`, Node.js 20 LTS standalone on `:3000`, static assets offloaded to S3 + CloudFront)
* **NestJS Backend API + Socket.IO** (`systemd` unit `voiceseek-backend.service`, Node.js 20 LTS on `:4000`, Redis adapter for multi-instance WebSockets)
* **Go Power Dialer Service** (`systemd` unit `voiceseek-dialer.service`, compiled static Go binary on `:8080`)
* **Managed Data Tier:** Amazon RDS PostgreSQL (Multi-AZ + Read Replica + RDS Proxy), Amazon ElastiCache Valkey/Redis (Multi-AZ Replication Group), Amazon S3

---

## Master Production Architecture & Progress Tracker

| Step | Phase | Sub-Parts | Focus Area |
| :--- | :--- | :--- | :--- |
| **Step 1** | Multi-AZ 3-Tier VPC, NAT & VPC Endpoints | 4 sub-parts (1.1 – 1.4) | Network Isolation & Zero NAT Data Waste |
| **Step 2** | Zero-Trust Security Groups, NACLs & AWS WAFv2 | 4 sub-parts (2.1 – 2.4) | Defense-in-Depth & Edge DDoS/OWASP Protection |
| **Step 3** | IAM Roles, KMS Encryption, IMDSv2 & Secrets Manager | 4 sub-parts (3.1 – 3.4) | Zero Static Keys & Hardware/Metadata Hardening |
| **Step 4** | Managed Data Tier (RDS Multi-AZ, RDS Proxy, ElastiCache, S3) | 4 sub-parts (4.1 – 4.4) | High Availability, Connection Pooling & Object Storage |
| **Step 5** | Golden AMI Pipeline with HashiCorp Packer (Immutable OS) | 4 sub-parts (5.1 – 5.4) | Pre-Baked Runtimes, Kernel Tuning & CIS Hardening |
| **Step 6** | Native Runtime Execution (`systemd`, `tmpfs` Secrets, Nginx) | 4 sub-parts (6.1 – 6.4) | Zero-Container Process Management & Cgroup Limits |
| **Step 7** | Launch Templates, Tiered ASGs, ALB, Route 53 & CloudFront | 5 sub-parts (7.1 – 7.5) | Multi-AZ Auto Scaling, Sticky WebSockets & CDN |
| **Step 8** | Zero-Downtime CI/CD (`CodePipeline`, `CodeBuild`, `CodeDeploy` & Instance Refresh) | 4 sub-parts (8.1 – 8.4) | CodeConnections GitHub Source, ARM64 Builds, Rolling Deploys & DB Migrations |
| **Step 9** | Production Observability, Auditing & Patch Management | 4 sub-parts (9.1 – 9.4) | CloudWatch Agent, X-Ray/OTel, Alarms, GuardDuty & SSM |
| **Step 10** | Terraform IaC Layout, Disaster Recovery & FinOps | 3 sub-parts (10.1 – 10.3) | Infrastructure as Code, Backups & Cost Optimization |

---

## High-Level Production Architecture

```text
Users / Telephony Webhooks
   │
   ▼
Route 53 (Alias) ──► CloudFront CDN (Static /_next/static/* from S3 OAC + API passthrough)
   │
   ▼
AWS WAFv2 (OWASP + Rate Limit)
   │
   ▼
Application Load Balancer (Public Subnets: us-east-2a, 2b, 2c | HTTPS:443 ACM TLS 1.3)
   ├── /*                     ──► ASG: Next.js Tier (Private Subnets, systemd :3000)
   ├── /api/v1/*, /webhooks/* ──► ASG: NestJS Tier  (Private Subnets, systemd :4000)
   ├── /socket.io/* (Sticky)  ──► ASG: NestJS Tier  (Private Subnets, systemd :4000)
   └── Internal VPC Call      ──► ASG: Go Dialer    (Private Subnets, Internal ALB :8080)
                                        │
         ┌──────────────────────────────┼──────────────────────────────┐
         ▼                              ▼                              ▼
   RDS Proxy ──► RDS PostgreSQL    ElastiCache Valkey/Redis       Amazon S3
   (Multi-AZ + Read Replica)       (Multi-AZ Replication Group)   (Recordings / Artifacts)
```

> **Why Teams Use Traditional EC2 Without Docker in Real Production:**
> * **Predictable Bare-Metal Latency & Zero Overhead:** No Docker daemon, overlay network NAT, or container runtime memory tax — critical for high-throughput Go network dialers and low-latency Node.js services.
> * **Battle-Tested AWS Primitives:** `systemd` + Packer Golden AMIs + ASG + CodeDeploy/Instance Refresh has fewer moving parts than Kubernetes while keeping full Multi-AZ high availability.
> * **Easy OS-Level Debugging & Kernel Tuning:** Direct access to `sysctl`, `perf`, `strace`, `journalctl`, and `ulimit` without container namespace indirection.

---

## Step 1: Multi-AZ 3-Tier VPC, NAT Gateways & VPC Endpoints
**Goal:** Isolate compute and database layers completely from the public internet across 3 Availability Zones (`us-east-2a`, `us-east-2b`, `us-east-2c`) with no single point of network failure.

* **Sub-part 1.1 — 3-Tier Subnet Topology (`10.0.0.0/16`):**
  * **Public Subnets (ALB + NAT Gateways ONLY):**
    * `10.0.0.0/20` (`us-east-2a`), `10.0.16.0/20` (`us-east-2b`), `10.0.32.0/20` (`us-east-2c`)
    * Route table: `0.0.0.0/0 → igw-xxx`
  * **Private App Subnets (EC2 Auto Scaling Groups — NO Public IPs):**
    * `10.0.64.0/19` (`us-east-2a`), `10.0.96.0/19` (`us-east-2b`), `10.0.128.0/19` (`us-east-2c`)
    * Route table (per AZ): `0.0.0.0/0 → nat-gw-<az>` (so EC2 can reach Twilio/Telnyx/OpenAI/OS repos without exposing inbound public IPs).
  * **Isolated Data Subnets (RDS + RDS Proxy + ElastiCache — ZERO Internet Route):**
    * `10.0.160.0/21` (`us-east-2a`), `10.0.168.0/21` (`us-east-2b`), `10.0.176.0/21` (`us-east-2c`)
    * Route table: Local VPC (`10.0.0.0/16`) ONLY — **no route to IGW or NAT Gateway**.
* **Sub-part 1.2 — Multi-AZ NAT Gateways (High Availability):**
  * In true production, deploy **1 NAT Gateway per AZ** (each with its own Elastic IP and dedicated private route table). If `us-east-2a` fails, instances in `2b` and `2c` still retain outbound internet connectivity.
* **Sub-part 1.3 — VPC Endpoints (Save NAT Data Charges & Keep AWS Traffic Private):**
  * **Gateway Endpoint (Free):** `com.amazonaws.us-east-2.s3` attached to private & isolated route tables (S3 recordings, CodeDeploy bundles, OS repo mirrors).
  * **Interface Endpoints (PrivateLink):**
    * `ssm`, `ssmmessages`, `ec2messages` (required for SSM Session Manager without internet/NAT dependency).
    * `secretsmanager`, `logs`, `monitoring` (keeps secrets & logs entirely on the AWS private backbone).
* **Sub-part 1.4 — VPC Flow Logs:**
  * Enable **VPC Flow Logs** on `voiceseek-prod-vpc` (`ALL` traffic, 1-minute aggregation) delivered to S3 (Parquet format + Partitioned) for security forensics and troubleshooting dropped packets.

---

## Step 2: Chained Zero-Trust Security Groups, NACLs & AWS WAFv2
**Goal:** Enforce strict least-privilege east-west and north-south traffic filtering, eliminate port `22` (SSH) completely, and block layer-7 attacks at the edge.

* **Sub-part 2.1 — Chained Security Groups:**
  * **`voiceseek-alb-sg` (Public ALB):**
    * Inbound: `TCP 80` and `TCP 443` from `0.0.0.0/0` (or restricted to CloudFront Managed Prefix List `com.amazonaws.global.cloudfront.origin-facing` if all traffic routes through CloudFront).
    * Outbound: `TCP 3000` → `voiceseek-frontend-sg`, `TCP 4000` → `voiceseek-backend-sg`.
  * **`voiceseek-frontend-sg` / `voiceseek-backend-sg` (App EC2 Tiers):**
    * Inbound: App port (`3000` or `4000`) **ONLY** from `voiceseek-alb-sg`.
    * **Port 22 (SSH): CLOSED (`0` rules).** Access is exclusively via AWS SSM Session Manager over HTTPS outbound/PrivateLink.
    * Outbound: `TCP 443` (external APIs / AWS endpoints), `TCP 8080` → `voiceseek-internal-alb-sg`, `TCP 5432`/`6379` → `voiceseek-db-sg`.
  * **`voiceseek-dialer-sg` (Go Dialer EC2 Tier):**
    * Inbound: `TCP 8080` **ONLY** from `voiceseek-internal-alb-sg`.
  * **`voiceseek-db-sg` (RDS, RDS Proxy & ElastiCache):**
    * Inbound: `TCP 5432` ONLY from `voiceseek-backend-sg`, `voiceseek-dialer-sg`, and `voiceseek-rds-proxy-sg`.
    * Inbound: `TCP 6379` ONLY from `voiceseek-backend-sg` and `voiceseek-dialer-sg`.
* **Sub-part 2.2 — Stateless Network ACLs (Defense-in-Depth):**
  * Configure Isolated Data Subnet NACL to explicitly **DENY** all traffic not originating from `10.0.64.0/18` (Private App Subnets) or `10.0.160.0/20` (Data Subnets) and block ephemeral non-VPC ports.
* **Sub-part 2.3 — AWS WAFv2 Attached to ALB / CloudFront:**
  * Enable AWS Managed Rule Groups:
    * `AWSManagedRulesCommonRuleSet` (OWASP Top 10: XSS, LFI, RFI)
    * `AWSManagedRulesSQLiRuleSet` (SQL Injection protection)
    * `AWSManagedRulesKnownBadInputsRuleSet` (Log4j, malformed headers)
    * `AWSManagedRulesAmazonIpReputationList` (Known botnets/scanners)
  * Add a **Rate-Based Rule**: block/CAPTCHA IPs exceeding e.g. `1,500` requests per 5 minutes (with higher/allowlisted thresholds for `/webhooks/*` Twilio/Telnyx/Stripe callbacks).
* **Sub-part 2.4 — AWS Shield Standard / Shield Advanced:**
  * Shield Standard is enabled automatically on ALB & CloudFront for L3/L4 SYN-flood and UDP reflection DDoS mitigation.

---

## Step 3: IAM Roles, KMS Encryption, IMDSv2 & Secrets Manager
**Goal:** Ensure zero static AWS credentials or `.env` secrets exist in Git, AMIs, or EBS disks, and harden instance metadata against SSRF attacks.

* **Sub-part 3.1 — Customer-Managed KMS Key (CMK):**
  * Create `alias/voiceseek-prod-kms` with automatic yearly key rotation enabled.
  * Encrypt **EBS root/data volumes**, **RDS storage & snapshots**, **ElastiCache**, **S3 buckets**, **Secrets Manager**, and **CloudWatch Log Groups** using this CMK.
* **Sub-part 3.2 — Least-Privilege EC2 Instance Profiles (One IAM Role Per Tier):**
  * Create separate roles (`voiceseek-frontend-ec2-role`, `voiceseek-backend-ec2-role`, `voiceseek-dialer-ec2-role`):
    * Attach `AmazonSSMManagedInstanceCore` (for Session Manager, Run Command, Patch Manager).
    * Attach `CloudWatchAgentServerPolicy` (metrics & logs).
    * Custom inline policy for S3 CodeDeploy artifacts (`s3:GetObject` read-only on `voiceseek-deploy-artifacts/*`).
    * Custom inline policy for Secrets Manager (`secretsmanager:GetSecretValue` scoped **only** to `arn:aws:secretsmanager:us-east-2:043699392309:secret:voiceseek/prod/*`) + `kms:Decrypt` scoped to that secret context.
    * **Frontend role gets ZERO database/telephony secret access.**
* **Sub-part 3.3 — Enforce IMDSv2 (Prevents SSRF Credential Theft):**
  * In every Launch Template under **Metadata options**:
    * `Metadata accessible`: `Enabled`
    * `Metadata version`: **`V2 only (token required)`** (`HttpTokens = required`)
    * `Metadata response hop limit`: **`1`** (`HttpPutResponseHopLimit = 1`)
* **Sub-part 3.4 — Secrets Manager + SSM Parameter Store Separation:**
  * **AWS Secrets Manager** (sensitive + rotatable): `voiceseek/prod/db` (RDS auto-rotating credentials), `voiceseek/prod/jwt`, `voiceseek/prod/telephony` (Twilio/Telnyx/Stripe/OpenAI keys).
  * **SSM Parameter Store** (non-sensitive config): `/voiceseek/prod/cors-origin`, `/voiceseek/prod/dialer-concurrency`, `/voiceseek/prod/log-level`.

---

## Step 4: Managed Production Data Tier (RDS Multi-AZ, RDS Proxy, ElastiCache & S3)
**Goal:** Decouple all state from EC2 instances so any EC2 server can be terminated, scaled, or replaced at any second with zero data loss.

* **Sub-part 4.1 — RDS PostgreSQL Multi-AZ + Read Replica:**
  * Instance: `db.m6g.large` (or `db.t4g.medium` to start), PostgreSQL 16+, **Multi-AZ DB Instance** (synchronous standby replica in a second AZ for <60s automatic failover).
  * Storage: `gp3` with autoscaling enabled (e.g., `100 GiB` → `1000 GiB`), KMS encrypted.
  * **Backups & Protection:** Automated daily backups (`14–35 days` retention), **Deletion Protection = Enabled**, **Performance Insights = Enabled** (7-day free or long-term), **Enhanced Monitoring** (`60s` granularity), Export PostgreSQL logs (`postgresql`, `upgrade`) to CloudWatch.
  * **Read Replica:** Optional async read replica in `us-east-2c` for heavy analytics/reporting queries.
* **Sub-part 4.2 — Amazon RDS Proxy (Critical for EC2 Auto Scaling):**
  * During traffic spikes, 20 NestJS/Go instances opening 50 connections each = 1,000 connections, which exhausts PostgreSQL RAM.
  * Deploy **RDS Proxy** in Private/Isolated Subnets pointing to `voiceseek-prod-db`: pools and multiplexes thousands of EC2 app connections into efficient DB connections, authenticates via Secrets Manager IAM auth, and cuts failover time by up to 66%.
* **Sub-part 4.3 — Amazon ElastiCache for Valkey / Redis (Multi-AZ Replication Group):**
  * Deploy a **Replication Group** (`1 Primary + 1–2 Replicas` across AZs) with **Multi-AZ Automatic Failover = Enabled**, **Encryption in-transit (TLS)**, **Encryption at-rest (KMS)**, and **AUTH token** stored in Secrets Manager.
  * Serves 3 critical roles in multi-EC2 production:
    1. **Socket.IO Redis Adapter** (so WebSocket messages broadcast across all NestJS EC2 instances).
    2. **BullMQ / Job Queues & Rate Limiting**.
    3. **Session / API Cache**.
* **Sub-part 4.4 — Amazon S3 Buckets (Hardened):**
  * `voiceseek-prod-media` (call recordings, exports): Block All Public Access, SSE-KMS encryption, Bucket Versioning, Lifecycle rule (Standard → Intelligent-Tiering after 30 days → Glacier Instant Retrieval after 90 days), Access Logging enabled.
  * `voiceseek-prod-deploy-artifacts`: Stores versioned CodeDeploy `.tar.gz` bundles with 30-day lifecycle expiration on old builds.

---

## Step 5: Golden AMI Pipeline with HashiCorp Packer (Immutable OS)
**Goal:** Never install packages (`apt install` / `npm install`) inside `user-data` during auto-scaling. Pre-bake hardened, ready-to-boot Golden AMIs so new EC2 instances pass ALB health checks in under 45 seconds.

> **Why Golden AMIs Matter in Real Production:**
> If an Auto Scaling Group launches 5 new instances during a traffic spike and `apt-get` or `nodejs.org` is slow or unreachable, your scale-out fails. With Packer, the AMI already contains exact pinned versions of Node.js, Nginx, CloudWatch Agent, CodeDeploy Agent, SSM Agent, and OS hardening.

* **Sub-part 5.1 — OS Choice & Hardening Baseline:**
  * Base AMI: **Ubuntu 24.04 LTS** (or **Amazon Linux 2023**) `arm64` (for Graviton `c7g`/`m7g`/`t4g`) or `x86_64`.
  * Kernel & Network Tuning (`/etc/sysctl.d/99-voiceseek.conf`):
    ```ini
    net.core.somaxconn = 65535
    net.ipv4.tcp_max_syn_backlog = 8192
    net.ipv4.ip_local_port_range = 1024 65535
    net.ipv4.tcp_tw_reuse = 1
    fs.file-max = 2097152
    vm.swappiness = 10
    ```
  * File Descriptor Limits (`/etc/security/limits.d/99-voiceseek.conf`):
    ```text
    voiceseek soft nofile 65536
    voiceseek hard nofile 65536
    ```
* **Sub-part 5.2 — Packer Template (`packer/voiceseek-base.pkr.hcl`):**
  ```hcl
  packer {
    required_plugins {
      amazon = {
        version = ">= 1.3.0"
        source  = "github.com/hashicorp/amazon"
      }
    }
  }

  variable "region" { default = "us-east-2" }
  variable "git_sha" { default = "manual" }

  source "amazon-ebs" "ubuntu_arm64" {
    region        = var.region
    instance_type = "c7g.medium"
    ssh_username  = "ubuntu"
    ami_name      = "voiceseek-prod-base-{{timestamp}}-${var.git_sha}"
    encrypt_boot  = true
    kms_key_id    = "alias/voiceseek-prod-kms"

    source_ami_filter {
      filters = {
        name                = "ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-arm64-server-*"
        root-device-type    = "ebs"
        virtualization-type = "hvm"
      }
      owners      = ["099720109477"] # Canonical
      most_recent = true
    }

    # Build inside private subnet using SSM Session Manager (no SSH port 22 needed!)
    communicator                 = "ssh"
    ssh_interface                = "session_manager"
    iam_instance_profile         = "voiceseek-packer-builder-role"
    subnet_id                    = "subnet-private-2a"
    associate_public_ip_address  = false
  }

  build {
    sources = ["source.amazon-ebs.ubuntu_arm64"]

    provisioner "shell" {
      scripts = [
        "scripts/01-base-hardening.sh",   # ufw/fail2ban/unattended-upgrades/CIS tweaks
        "scripts/02-install-agents.sh",   # amazon-cloudwatch-agent, codedeploy-agent, awscli v2, jq
        "scripts/03-install-runtimes.sh", # Node.js 20 LTS, nginx, voiceseek system user
        "scripts/04-bake-app.sh"          # (Optional for Immutable AMI mode) install prebuilt Go/Nest/Next artifacts
      ]
    }
  }
  ```
* **Sub-part 5.3 — Two Industry Patterns (Immutable vs. Hybrid Golden AMI):**
  * **Pure Immutable AMI:** `04-bake-app.sh` downloads the exact built Go binary + NestJS/Next.js bundles into `/opt/voiceseek` inside the AMI. Deploys use **ASG Instance Refresh** (zero SSH, zero CodeDeploy agent complexity, 100% identical servers).
  * **Hybrid Golden AMI + CodeDeploy:** AMI contains OS + Node.js + Agents; CodeDeploy pushes new app builds onto running EC2 instances in ~15 seconds. (Both are standard in real-world production—Step 8 covers both!).
* **Sub-part 5.4 — Alternative AWS-Native Tool:**
  * **EC2 Image Builder** can replace Packer if you want an AWS-managed pipeline with built-in STIG/CIS vulnerability testing and scheduled weekly rebuilds for OS CVEs.

---

## Step 6: Native Runtime Execution (`systemd`, `tmpfs` Secrets & Nginx)
**Goal:** Run Go, NestJS, and Next.js directly on Linux using `systemd` (no Docker, no PM2) with kernel-enforced security sandboxing, memory isolation, and secrets loaded strictly in RAM.

* **Sub-part 6.1 — Secrets Loader into In-Memory `tmpfs` (`/opt/voiceseek/bin/fetch-env.sh`):**
  * Never write production secrets permanently to `/etc/` or EBS. Mount a RAM-only `tmpfs` directory at `/run/voiceseek` (wiped automatically on poweroff/reboot) and fetch secrets at service start via IAM role:
    ```bash
    #!/usr/bin/env bash
    set -euo pipefail
    umask 077
    mkdir -p /run/voiceseek
    chown voiceseek:voiceseek /run/voiceseek

    DB_JSON=$(aws secretsmanager get-secret-value --secret-id voiceseek/prod/db --query SecretString --output text)
    APP_JSON=$(aws secretsmanager get-secret-value --secret-id voiceseek/prod/app --query SecretString --output text)

    {
      echo "NODE_ENV=production"
      echo "DATABASE_URL=postgresql://$(echo "$DB_JSON" | jq -r .username):$(echo "$DB_JSON" | jq -r .password)@voiceseek-rds-proxy.proxy-xxx.us-east-2.rds.amazonaws.com:5432/voiceseek?sslmode=require"
      echo "$APP_JSON" | jq -r 'to_entries[] | "\(.key)=\(.value)"'
    } > /run/voiceseek/backend.env
    chown voiceseek:voiceseek /run/voiceseek/backend.env
    chmod 400 /run/voiceseek/backend.env
    ```
* **Sub-part 6.2 — `systemd` Unit for Go Dialer (`/etc/systemd/system/voiceseek-dialer.service`):**
  ```ini
  [Unit]
  Description=VoiceSeek Go Power Dialer Service
  After=network-online.target
  Wants=network-online.target

  [Service]
  Type=simple
  User=voiceseek
  Group=voiceseek
  WorkingDirectory=/opt/voiceseek/dialer
  PermissionsStartOnly=true
  ExecStartPre=/opt/voiceseek/bin/fetch-env.sh
  EnvironmentFile=/run/voiceseek/dialer.env
  ExecStart=/opt/voiceseek/dialer/voiceseek-dialer
  ExecReload=/bin/kill -HUP $MAINPID

  # Graceful shutdown for active calls / HTTP draining
  KillSignal=SIGTERM
  TimeoutStopSec=35
  Restart=always
  RestartSec=3

  # High-concurrency limits & Cgroup resource protection
  LimitNOFILE=65536
  MemoryMax=1536M

  # Security Sandboxing (zero container overhead, kernel-enforced)
  NoNewPrivileges=true
  PrivateTmp=true
  ProtectSystem=strict
  ProtectHome=true
  ReadWritePaths=/var/log/voiceseek
  CapabilityBoundingSet=
  RestrictAddressFamilies=AF_INET AF_INET6 AF_UNIX

  StandardOutput=journal
  StandardError=journal
  SyslogIdentifier=voiceseek-dialer

  [Install]
  WantedBy=multi-user.target
  ```
* **Sub-part 6.3 — `systemd` Unit for NestJS API (`/etc/systemd/system/voiceseek-backend.service`):**
  * Runs compiled JS (`node --enable-source-maps /opt/voiceseek/backend/dist/main.js`) with `--max-old-space-size=1536` (for a 2 GB allocation), `KillSignal=SIGTERM`, `TimeoutStopSec=35` (so Express/Nest `app.enableShutdownHooks()` finishes in-flight requests before exit).
  * For multi-core machines (`4+ vCPU`), either use Node `cluster` module or systemd template units (`voiceseek-backend@1.service`, `voiceseek-backend@2.service` on ports `4001`, `4002` behind local Nginx upstream).
* **Sub-part 6.4 — `systemd` Unit for Next.js + Local Nginx Upstream (`/etc/systemd/system/voiceseek-frontend.service`):**
  * Build Next.js with `output: 'standalone'` (`node /opt/voiceseek/frontend/.next/standalone/server.js`), so `node_modules` bloat is eliminated and startup takes <1 second.
  * Optional local **Nginx** (`127.0.0.1:80 → 127.0.0.1:3000`) on EC2 provides Brotli/Gzip compression, slowloris buffering, keepalive connection pooling to Node.js, and instant `503` maintenance/health responses.

---

## Step 7: Launch Templates, Tiered ASGs, ALB, Route 53 & CloudFront
**Goal:** Configure separate Auto Scaling Groups per tier across 3 AZs with Spot/On-Demand mixing, ALB graceful draining, sticky WebSockets, and CloudFront static offloading.

* **Sub-part 7.1 — Launch Templates (Per Tier):**
  * `voiceseek-frontend-lt`, `voiceseek-backend-lt`, `voiceseek-dialer-lt`:
    * AMI: Latest Golden AMI from Step 5.
    * Instance type: Graviton `c7g.medium` / `t4g.medium` (or `c6i.large` x86).
    * EBS: `20 GiB gp3`, `Encrypted = true`, `DeleteOnTermination = true`.
    * Monitoring: **Detailed CloudWatch Monitoring (1-minute intervals)** enabled (required for fast ASG scaling reactions!).
    * Metadata: IMDSv2 required (`HopLimit = 1`).
* **Sub-part 7.2 — Tiered Auto Scaling Groups (Multi-AZ + Mixed Instances + Warm Pools):**
  * Spread across all 3 Private App Subnets (`2a`, `2b`, `2c`).
  * **Capacity & Mixed Instances Policy:**
    * Base On-Demand: `2` instances (guaranteed availability across 2 AZs).
    * Above base (`2 → 10` max): `70% Spot` (across `c7g.medium`, `c7g.large`, `m7g.medium` using `price-capacity-optimized` strategy) + `30% On-Demand`.
    * **Capacity Rebalancing = Enabled** (proactively replaces Spot instances before AWS 2-minute interruption notice).
  * **Health Check Type:** **`ELB`** (not just EC2!) with `HealthCheckGracePeriod = 120s`.
  * **Target Tracking Scaling Policies:**
    * Backend/Frontend ASG: Target CPU = `60%` OR `ALBRequestCountPerTarget = 800`.
    * Go Dialer ASG: Scale on custom CloudWatch metric (e.g., active concurrent calls / Redis dial queue depth).
  * **ASG Warm Pool (Optional for Spike Protection):** Keeps `1–2` pre-initialized `Stopped` instances ready to join the ALB in ~20 seconds during sudden traffic surges.
* **Sub-part 7.3 — Application Load Balancer (Public + Internal) & Graceful Draining:**
  * **Public ALB (`voiceseek-prod-alb`):**
    * Listeners: `HTTP:80 → 301 Redirect to HTTPS:443`; `HTTPS:443` with ACM Certificate and TLS 1.3 policy (`ELBSecurityPolicy-TLS13-1-2-2021-06`).
    * Target Groups (`Target type: instance`):
      * `voiceseek-frontend-tg` (`:3000`, health check `/api/health`, `200`, interval `15s`, healthy `2`, unhealthy `2`).
      * `voiceseek-backend-tg` (`:4000`, health check `/health`, **Deregistration delay = `30s`**, **Stickiness = Enabled (`lb_cookie`, 1 day)** for Socket.IO handshake stability).
    * Enable **ALB Access Logs** to S3 for auditing every HTTP request, client IP, TLS cipher, and backend latency.
  * **Internal ALB (`voiceseek-dialer-internal-alb`):**
    * Scheme: `internal` (Private Subnets only), routes NestJS → Go Dialer (`:8080`) across AZs with health checks.
* **Sub-part 7.4 — Graceful Zero-Downtime Connection Draining (Critical Production Detail):**
  * When ASG scales in or deploys, ALB sets the instance state to `draining` for `30s` (stops sending *new* connections while letting *existing* requests finish).
  * Your NestJS/Go `SIGTERM` handler must wait for active requests/WebSockets to drain before exiting, and `systemd` `TimeoutStopSec=35` must exceed ALB deregistration delay (`30s`).
* **Sub-part 7.5 — Route 53 + Amazon CloudFront CDN:**
  * **CloudFront Distribution** in front of `voiceseek.shumon.site`:
    * Origin 1 (S3 Bucket via **Origin Access Control / OAC**): serves `/_next/static/*` and public media directly from edge caches (cuts EC2 load by 60–80%).
    * Origin 2 (Public ALB): forwards dynamic SSR, `/api/*`, `/webhooks/*`, and `/socket.io/*` with caching disabled (`CachingDisabled`) and `AllViewerExceptHostHeader` origin request policy.
  * **Route 53:** `A (Alias)` + `AAAA (Alias)` for `voiceseek.shumon.site` pointing to CloudFront (with Route 53 Health Checks for failover monitoring).

---

## Step 8: Zero-Downtime CI/CD (`AWS CodePipeline`, `CodeBuild`, `CodeDeploy` & Instance Refresh)
**Goal:** Automate native ARM64 builds, security checks, database migrations, and zero-downtime deployments inside AWS with **AWS CodePipeline + CodeConnections + CodeBuild** (and zero long-lived IAM keys). *(Alternative pattern: GitHub Actions OIDC calling STS `AssumeRoleWithWebIdentity`.)*

* **Sub-part 8.1 — AWS CodeConnections (`voiceseek-github-conn`) + IAM Service Roles (Zero Static Keys):**
  * Create **AWS CodeConnections** (`voiceseek-github-conn`) authorizing the AWS Connector for GitHub App on **`acoscale/voiceseek`** only.
  * CodePipeline & CodeBuild assume dedicated least-privilege AWS IAM Service Roles (`voiceseek-codebuild-role`, `voiceseek-codepipeline-role`) scoped strictly to `s3://voiceseek-prod-deploy-artifacts-043699392309/*`, `voiceseek-prod-kms`, and CloudWatch Logs.
* **Sub-part 8.2 — Build & Artifact Pipeline (`AWS CodeBuild` ARM64 + `buildspec.yml`):**
  1. CodePipeline (`voiceseek-prod-pipeline`) watches `main` via CodeConnections and triggers **AWS CodeBuild** (`Amazon Linux 2023 ARM64` runner so `bcrypt`, `@prisma/client`, Next.js SWC, and Go compile natively for `t4g`).
  2. Run unit tests + `pnpm audit` / `govulncheck` + static lint.
  3. Compile **Go binary** (`CGO_ENABLED=0 GOOS=linux GOARCH=arm64 go build -ldflags="-s -w"`).
  4. Build **NestJS** (`pnpm build` + prod `node_modules`) and **Next.js** (`pnpm build` with `https://voiceseek.shumon.site` + `wss://voiceseek.shumon.site`).
  5. Package `dialer.tar.gz`, `backend.tar.gz`, `frontend.tar.gz`, and `bootstrap-instance.sh` (each containing `deploy/ec2/` runtime configs) → upload automatically to `s3://voiceseek-prod-deploy-artifacts-043699392309/releases/current/`.
* **Sub-part 8.3 — Database Migration Gate (Before Traffic Cutover):**
  * Run `pnpm prisma migrate deploy` **once** before rolling out new app servers via **CodeBuild VPC runner** (in `Private App Subnets`) or **AWS SSM Run Command** targeting one Backend instance — **never** run `prisma migrate deploy` concurrently inside 10 booting ASG instances!
  * Rule: Always write **backward-compatible (expand-and-contract) migrations** so old instances running during a rolling deploy don't crash on missing columns.
* **Sub-part 8.4 — Two Production Deployment Strategies (CD):**
  * **Strategy A — AWS CodeDeploy Blue/Green or Rolling (Fast Code Deploys ~60s):**
    * `appspec.yml` lifecycle hooks executed by `codedeploy-agent`:
      1. `ApplicationStop` → `systemctl stop voiceseek-backend` (if running)
      2. `BeforeInstall` → clean `/opt/voiceseek/backend` staging dir
      3. `AfterInstall` → set `chown voiceseek:voiceseek`, run `fetch-env.sh`
      4. `ApplicationStart` → `systemctl start voiceseek-backend`
      5. `ValidateService` → loop `curl -sf http://127.0.0.1:4000/health` (if it fails, CodeDeploy **automatically rolls back**!).
    * **Blue/Green mode:** CodeDeploy provisions a brand-new Green ASG, deploys & validates, shifts ALB traffic over, and keeps Blue warm for X minutes for instant 1-click rollback.
  * **Strategy B — Packer Immutable AMI + ASG Instance Refresh (Zero Drift):**
    * CI runs Packer to create `ami-new`, updates Launch Template default version, and runs:
      ```bash
      aws autoscaling start-instance-refresh \
        --auto-scaling-group-name voiceseek-backend-asg \
        --preferences '{"MinHealthyPercentage":100,"MaxHealthyPercentage":125,"InstanceWarmup":90,"AutoRollback":true}'
      ```
    * Configured with **CloudWatch Alarm Rollback** (if ALB 5xx spikes during refresh, ASG automatically reverts to the previous Launch Template version!).

---

## Step 9: Production Observability, Auditing & Patch Management
**Goal:** Gain full visibility into OS metrics, application logs, distributed traces, security threats, and automated OS patching without SSHing into servers.

* **Sub-part 9.1 — CloudWatch Unified Agent (`/opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json`):**
  * EC2 does **not** send memory, swap, disk usage, or process logs by default. Configure the CloudWatch Agent in the Golden AMI to collect:
    * **Metrics (60s):** `mem_used_percent`, `disk_used_percent`, `swap_used_percent`, `netstat_tcp_established`, `netstat_tcp_time_wait`, `procstat` (CPU/RSS of `voiceseek-dialer` & `node`).
    * **Logs:** Ship structured JSON logs from `journald` / `/var/log/voiceseek/*.log` to CloudWatch Log Groups (`/voiceseek/prod/backend`, `/voiceseek/prod/dialer`, `/voiceseek/prod/frontend`) with `30–90 day` retention (never `Never Expire`!).
* **Sub-part 9.2 — Distributed Tracing (OpenTelemetry / AWS X-Ray):**
  * Run the **AWS Distro for OpenTelemetry (ADOT)** Collector as a `systemd` service on localhost (`:4317` gRPC / `:4318` HTTP).
  * NestJS and Go emit OTel traces (`Next.js → NestJS → Go Dialer → RDS / Redis / Twilio`), allowing you to pinpoint exact millisecond bottlenecks across services in AWS X-Ray or Grafana Tempo.
* **Sub-part 9.3 — Actionable CloudWatch Alarms + SNS → Slack / PagerDuty:**
  * **Critical (Page On-Call):**
    * ALB `HTTPCode_ELB_5XX_Count` or `HTTPCode_Target_5XX_Count` > 1% for 2 minutes
    * Target Group `UnHealthyHostCount` >= 1 for 2 minutes
    * RDS `CPUUtilization` > 85%, `FreeStorageSpace` < 15%, `DatabaseConnections` > 80%
    * ElastiCache `Evictions` > 0 or `EngineCPUUtilization` > 80%
  * **Warning (Slack Alert):**
    * EC2 `disk_used_percent` > 75% or `mem_used_percent` > 85%
    * ASG `GroupInServiceInstances` == `MaxSize` (hitting scaling ceiling!)
    * SSL Certificate expiry / WAF blocked spike
* **Sub-part 9.4 — Security Auditing & Automated Patching:**
  * **AWS CloudTrail:** Multi-region trail logging all AWS API calls to an immutable S3 bucket (Object Lock).
  * **Amazon GuardDuty:** Continuous threat detection (detects crypto-mining, anomalous API calls, port scans, compromised EC2 roles).
  * **AWS Systems Manager (SSM) Session Manager:** All interactive shell sessions are authenticated via IAM, audited in CloudTrail, and full terminal transcripts streamed to S3/CloudWatch.
  * **SSM Patch Manager:** Weekly Maintenance Window (e.g., Sunday 03:00 UTC) patching `10%` of ASG instances at a time with `CRITICAL`/`SECURITY` OS patches (or even better: rebuild Golden AMIs weekly via Packer + Instance Refresh!).

---

## Step 10: Terraform IaC Layout, Disaster Recovery & FinOps
**Goal:** Manage 100% of infrastructure reproducibly as code, verify disaster recovery SLAs, and optimize production AWS spend.

* **Sub-part 10.1 — Real-World Terraform Repository Structure:**
  ```text
  infra/
  ├── bootstrap/                 # S3 state bucket (versioned + KMS) & state lock
  ├── modules/
  │   ├── vpc/                   # 3-tier VPC, NATs, Endpoints, Flow Logs
  │   ├── security/              # WAFv2, KMS, SGs, IAM Roles & CodePipeline/CodeBuild Roles
  │   ├── data/                  # RDS Multi-AZ, RDS Proxy, ElastiCache, S3
  │   ├── alb-cdn/               # ALB, ACM, Route 53, CloudFront
  │   └── ec2-tier/              # Reusable Launch Template + ASG + Target Group + Alarms
  └── environments/
      ├── staging/
      └── prod/
          ├── main.tf            # Calls modules/ec2-tier for frontend, backend, dialer
          ├── variables.tf
          └── backend.tf         # S3 remote state + use_lockfile = true
  ```
* **Sub-part 10.2 — Disaster Recovery (RTO / RPO) & Backups:**
  * **AWS Backup:** Central backup plan copying RDS snapshots & S3 recordings cross-region (`us-east-2` → `us-west-2`) daily to protect against regional outages or account compromise.
  * **Chaos / Failover Drills:** Quarterly test of `Reboot RDS with Failover`, terminating an AZ's EC2 instances, and restoring RDS from snapshot into staging to verify actual **RTO (<15 min)** and **RPO (<5 min)**.
* **Sub-part 10.3 — FinOps & Real-World Cost Optimization:**
  * **Graviton (`c7g` / `m7g` / `t4g` / `db.m6g`):** ~20–40% better price/performance over x86 for Go & Node.js.
  * **Compute Savings Plans (1-year No Upfront):** ~28–35% discount on baseline 24/7 EC2 instances + RDS Reserved Instances (~35–40% off).
  * **Spot Instances for Burst ASG Capacity:** Up to 70% off during traffic spikes.
  * **VPC Endpoints vs NAT:** S3 Gateway Endpoint eliminates ~$0.045/GB NAT processing on recordings and deploy bundles.
  * **Estimated Production Cost Range (`us-east-2`):**
    * **Lean HA Production (~$180–$260/mo):** 1 NAT GW, `t4g.medium` ASGs (min 2), `db.t4g.small` Multi-AZ, `cache.t4g.micro` Multi-AZ, ALB.
    * **Full Enterprise 3-AZ High-Scale (~$450–$900+/mo):** 3 NAT GWs, `c7g.large` tiered ASGs, `db.m6g.large` Multi-AZ + RDS Proxy, ElastiCache Multi-AZ, WAF, CloudFront, Interface Endpoints.
