# AWS ALB, Target Groups, Launch Templates, ASG, Parameter Store & End-to-End Runtime Q&A

**Provider:** AWS (`us-east-2` / Ohio)  
**Topic:** Application Load Balancers (Public & Internal), Target Groups, Sticky Sessions, Launch Templates, Auto Scaling Groups, SSM Parameter Store Service Discovery, DNS Cutover, and Real Production Troubleshooting

---

## Q1: What is an Application Load Balancer (ALB), how does it work, explain everything we configured for `voiceseek-prod-alb` and `voiceseek-dialer-internal-alb`, how can I easily understand it, and how is it used in real-world production?

### Short Summary

An **Application Load Balancer (ALB)** is a **Layer-7 (HTTP/HTTPS) reverse proxy and traffic router** managed by AWS. It sits in front of your Auto Scaling Groups (`frontend`, `backend`, `dialer`), terminates HTTPS TLS encryption using your **ACM certificate** (`shumon.site` / `*.shumon.site`), passes requests through **AWS WAF** (`voiceseek-prod-waf`), and routes each URL path (`/api/v1/*`, `/webhooks/*`, `/socket.io/*`, `/health`, or `/`) to the exact healthy EC2 tier that should handle it.

For VoiceSeek, we built **two ALBs**:
1. **`voiceseek-prod-alb` (Public / Internet-facing):** Lives in Public Subnets (`2a/2b/2c`), handles all user/webhook traffic over `HTTPS:443` (and redirects `HTTP:80 → 301 HTTPS:443`), protected by `voiceseek-prod-waf`, and splits traffic between **Backend** and **Frontend**.
2. **`voiceseek-dialer-internal-alb` (Internal / Private-only):** Lives strictly in Private App Subnets (`2a/2b/2c`) with no public IP, letting Backend EC2 instances talk cleanly to Dialer EC2 instances over `HTTP:8080` inside the VPC.

---

### Detailed Explanation

#### 1. Easy Mental Model: The Hotel Reception Desk + Internal Intercom

Imagine VoiceSeek as a **3-department hotel**:
* **Public ALB (`voiceseek-prod-alb`) = The Main Front Lobby Receptionist**
  * Every guest arrives at one front address (`https://voiceseek.shumon.site`).
  * First, **HTTPS TLS** checks the guest's encrypted badge, and **WAF** scans their luggage.
  * If a guest came through the unencrypted side door (`HTTP:80`), the receptionist politely sends them straight to the secure front door (`301 Redirect → HTTPS:443`).
  * Then the receptionist looks at **where they want to go**:
    * Looking for `/api/v1/*`, `/webhooks/*`, `/socket.io/*`, or `/health`? → Sends them to the **Backend Team (`voiceseek-backend-tg`)**.
    * Looking for anything else (`/`, `/login`, `/dashboard`, JS/CSS)? → Sends them to the **Frontend Team (`voiceseek-frontend-tg`)**.
* **Internal Dialer ALB (`voiceseek-dialer-internal-alb`) = The Staff-Only Back-Office Intercom**
  * Guests outside on the street **cannot** walk up to the Dialer department (`Internal` scheme = private VPC IPs only, `voiceseek-internal-alb-sg` only accepts `8080` from `voiceseek-backend-sg`).
  * Only the Backend team calls the Dialer via its internal DNS (`internal-voiceseek-dialer-internal-alb-612972291.us-east-2.elb.amazonaws.com:8080`). Even if Dialer scales from 1 EC2 to 3 EC2s, Backend keeps calling that **one fixed internal ALB DNS**.

---

#### 2. How ALB Works Under the Hood

1. **Multi-AZ ALB Nodes (`Public 2a/2b/2c` or `Private App 2a/2b/2c`):**
   * An ALB is not 1 VM — AWS runs managed proxy nodes across all 3 Availability Zones (`3.129.186.13`, `52.14.247.32`, `3.149.72.184`) and scales them automatically under traffic spikes.
2. **Listeners (`HTTP:80`, `HTTPS:443`, `HTTP:8080`):**
   * A **Listener** checks incoming connection protocol + port (`Port 443` with ACM cert `e6fc8712-45f4-45dc-8948-db01464c5246` and TLS policy `ELBSecurityPolicy-TLS13-1-2-2021-06`).
   * **TLS Termination:** The ALB decrypts HTTPS at the edge using the ACM private key, then sends plain HTTP over the private VPC network (`10.0.x.x`) to your EC2 Nginx (`:3000` or `:4000`). That saves EC2 CPU and eliminates managing SSL certificates inside EC2!
3. **Priority-Ordered Listener Rules:**
   * Rules on a Listener are evaluated from lowest priority number (`10`) down to **`Default`** (last).
   * In `voiceseek-prod-alb` (`HTTPS:443`):
     * **Priority `10` (`route-to-backend-api`):** `Path is /api/v1/* OR /webhooks/* OR /socket.io/* OR /health` → Forward to **`voiceseek-backend-tg`** (with stickiness `3600s`).
     * **Default rule:** Forward everything else → **`voiceseek-frontend-tg`**.
4. **`X-Forwarded-*` Headers:**
   * ALB automatically attaches `X-Forwarded-For` (real client IP), `X-Forwarded-Proto: https`, and `X-Forwarded-Port: 443` so Backend/Frontend know the real user IP and that the original request was HTTPS.

---

#### 3. Explaining Everything We Configured on Both ALBs

| Setting | `voiceseek-prod-alb` (Public) | `voiceseek-dialer-internal-alb` (Internal) | Why We Set It That Way |
|---|---|---|---|
| **Scheme** | `Internet-facing` | `Internal` | Frontend + Public API + Twilio/Stripe webhooks come from the internet; Dialer is internal-only. |
| **Subnets** | Public `2a`, `2b`, `2c` | Private App `2a`, `2b`, `2c` | Public ALB needs an Internet Gateway (`IGW`) route; Internal ALB stays completely off the public internet. |
| **Security Group** | `voiceseek-alb-sg` (`80`, `443` from `0.0.0.0/0`) | `voiceseek-internal-alb-sg` (`8080` from `voiceseek-backend-sg` only) | Enforces least privilege so nobody outside Backend can even TCP-connect to Dialer. |
| **Listeners** | `HTTP:80 → 301 HTTPS:443`; `HTTPS:443` | `HTTP:8080` | Forces 100% encrypted traffic on public edge; avoids internal cert overhead inside private VPC. |
| **ACM Certificate** | `shumon.site` / `*.shumon.site` (RSA 2048) | None | Single wildcard cert covers `voiceseek.shumon.site` and auto-renews via Namecheap CNAME (`_04431f5d025a...`). |
| **WAF Integration** | `voiceseek-prod-waf` attached | None | Inspects and blocks SQLi/XSS/floods on public traffic before it hits Backend/Frontend. |

---

#### 4. How ALBs Are Used in Real-World Production

1. **Single-Domain Path Routing (Zero CORS Headaches):**
   * Routing `/` to Frontend and `/api/v1/*` + `/socket.io/*` to Backend under **one domain** (`https://voiceseek.shumon.site`) eliminates browser cross-origin preflight overhead and simplifies cookies (`SameSite=Lax`).
2. **Never Hardcode ALB IPs:**
   * AWS periodically scales and swaps ALB IPs behind the scenes (`voiceseek-prod-alb-19195851.us-east-2.elb.amazonaws.com`). Production DNS always uses a **CNAME** (for subdomains like `voiceseek.shumon.site`) or **Route 53 Alias / ANAME** (for apex `@`).
3. **Idle Timeout & Long-Lived Connections:**
   * Default ALB idle timeout is `60s`. For WebSockets (`socket.io`), streaming AI responses, or large uploads, teams tune `Idle timeout` (e.g., `120–300s`) and keep Backend HTTP keep-alive timeout **slightly higher** than ALB's (`65s` > `60s`) to prevent random `502 Bad Gateway` race conditions.

---

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — ALB vs. NLB:**
  * **ALB (Layer 7)** understands URL paths, headers, cookies, HTTP redirects, and WAF.
  * **NLB (Layer 4)** only sees TCP/UDP packets (sub-millisecond latency, static IPs, non-HTTP protocols like raw SIP/RTP or Postgres).
* **Gotcha 2 — Recreating an ALB Changes Its DNS Name:**
  * Every ALB gets a unique random suffix (`voiceseek-prod-alb-19195851...` vs old `voiceseek-prod-alb-1014916095...`). Deleting and recreating an ALB requires updating your DNS CNAME!

---
---

## Q2: What is an ALB Target Group, how do Health Checks, Deregistration Delay, and Sticky Sessions work, and explain all 3 Target Groups we created?

### Short Summary

A **Target Group** is the **dynamic pool of healthy EC2 instances** behind an ALB Listener rule. The ALB never sends requests directly to an ASG by name — instead, the **ASG automatically registers/deregisters** newly booted EC2 instances into the Target Group, and the **Target Group continuously pings each EC2's health endpoint** (`/health` or `/`). Only **`Healthy`** instances receive user traffic.

For VoiceSeek, we created 3 Target Groups matching each app tier's Nginx/Go port:
* **`voiceseek-frontend-tg`** → `HTTP:3000`, health check `/`, Stickiness **Off**
* **`voiceseek-backend-tg`** → `HTTP:4000`, health check `/health`, Stickiness **On (`lb_cookie`, `1 day`)**
* **`voiceseek-dialer-tg`** → `HTTP:8080`, health check `/health`, Stickiness **Off**

---

### Detailed Explanation

#### 1. Easy Mental Model: The Restaurant Waiter & Kitchen Lineup

* **ALB** = Head Host taking orders at the door.
* **Target Group** = The clipboard listing which cooks are currently in the kitchen and **actually ready to cook**.
* Every 15 seconds, the Target Group calls into the kitchen: *"Hey, `/health` — are you ready?"*
  * If a cook answers `200 OK` twice in a row → marked **`Healthy`** (put on the active roster).
  * If a cook is still putting on their apron (`bootstrap-instance.sh` running) → marked **`Initial`** (no customer orders yet).
  * If a cook burns out (`502` / `503` / timeout twice in a row) → marked **`Unhealthy`** (immediately removed from customer traffic, and ASG replaces them).
  * When a shift ends (`Scale-in` or `Instance Refresh`) → marked **`Draining`** for **30 seconds (`Deregistration delay`)** so in-flight HTTP requests finish cleanly without dropping active users!

---

#### 2. How Health Checks, Deregistration Delay, and Stickiness Work

1. **Health Check Parameters (`2/2`, `5s` timeout, `15s` interval):**
   * **Path (`/` or `/health`):** Every 15 seconds, ALB nodes hit `http://<EC2_PRIVATE_IP>:<PORT><PATH>`.
   * **Healthy threshold (`2`) / Unhealthy threshold (`2`):** Takes `2 × 15s = 30s` of `200` responses for a new EC2 to start receiving traffic, and `~30s` to stop routing to a dead EC2.
   * **Notice the difference in `/health` HTTP codes:**
     * Go Dialer's `/health` returns `503` when DB/Redis is down → TG immediately marks Dialer **`Unhealthy`** if DB fails!
     * NestJS Backend's `/health` returns `200` even when `"status":"degraded"` → TG kept Backend **`Healthy`** at the Nginx/NestJS layer while we inspected `"db":"disconnected"`. (In strict production, returning `503` when DB is down ensures broken Backend nodes never take traffic!)
2. **Deregistration Delay (`30s` instead of AWS default `300s`):**
   * Default AWS drain time is **5 minutes (`300s`)**, which makes rolling deployments agonizingly slow. Lowering it to **`30s`** lets existing API calls finish while letting ASG rollouts finish 10× faster.
3. **Sticky Sessions (`lb_cookie` on `voiceseek-backend-tg`):**
   * Look at the `Set-Cookie: AWSALBTG=...` headers we saw on `https://voiceseek.shumon.site/health`!
   * **Why Backend needs Stickiness:** Socket.IO starts with HTTP long-polling (`GET /socket.io/?EIO=4&transport=polling`) before upgrading to WebSocket (`wss://`). If polling request #1 hits Backend EC2 #1 and request #2 hits Backend EC2 #2, Socket.IO throws `Session ID unknown` (`400`)! `AWSALBTG` pins that client's session to the same Backend EC2.
   * **Why Frontend & Dialer have Stickiness OFF:** Next.js SSR and the Go Dialer are **100% stateless** (state lives in RDS & ElastiCache Valkey), so spreading requests evenly across all EC2s gives better load balancing.

---

#### 3. How Target Groups Are Used in Real-World Production

* **Zero-Downtime Blue/Green & Weighted Canary Rollouts:** Production ALB rules can forward `90%` traffic to `backend-tg-v1` and `10%` to `backend-tg-v2` to safely test a new release on real traffic before shifting `100%`.
* **Graceful Shutdown Hooks (`SIGTERM`):** Apps catch `SIGTERM` from `systemd` during `Draining`, stop accepting new work, finish current DB transactions inside the `30s` deregistration window, and exit `0`.

---

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — Target Port vs. Health Check Path:**
  * Earlier we caught `voiceseek-dialer-tg` accidentally set to port `4000` instead of `8080` — Target Group port (`3000`, `4000`, `8080`) **cannot be changed after creation**; you must recreate the TG!
  * Also: Next.js frontend didn't have an `/api/health` route, so `voiceseek-frontend-tg` uses `/` (which returns `200` SSR).
* **Gotcha 2 — Health Check Passing From ALB Requires Security Group Rule:**
  * ALB sends health checks from **`voiceseek-alb-sg`** (for Public ALB) or **`voiceseek-internal-alb-sg`** (for Internal ALB) to the EC2's Security Group (`3000`/`4000`/`8080`). Missing that SG rule causes health check **`Request timed out`**.

---
---

## Q3: What are Launch Templates and Auto Scaling Groups (ASG), how do they work together, explain every setting we used across `frontend`, `backend`, and `dialer`, and how are they used in real-world production?

### Short Summary

* A **Launch Template (`lt-...`)** is the **immutable blueprint** describing *how* to launch 1 EC2 instance (which **Golden AMI**, **instance type `t4g.micro`**, **Security Group**, **IAM Instance Profile**, **IMDSv2 hardening**, **`Role` tag**, and **User-Data boot script**).
* An **Auto Scaling Group (`asg`)** is the **fleet manager** that uses that Launch Template to keep `Min (1) .. Max (3)` healthy instances running across multiple Availability Zones (`private-app-2a/2b/2c`), automatically **replacing dead instances** (`EC2 + ELB` health checks) and **adding/removing capacity** when CPU crosses `60%`.

---

### Detailed Explanation

#### 1. Easy Mental Model: The Cookie Cutter & the Bakery Manager

* **Golden AMI (`ami-096aab03fcd2eeab9`)** = Pre-baked dough recipe (Ubuntu 24.04 ARM64, Node 22, Nginx, AWS CLI, CloudWatch Agent).
* **Launch Template (`voiceseek-backend-lt`)** = The **cookie cutter + assembly instructions** (*"Use `t4g.micro`, put on `voiceseek-backend-sg`, attach `voiceseek-backend-ec2-role`, label `Role=backend`, and run `bootstrap-instance.sh` from S3 on boot"*).
* **Auto Scaling Group (`voiceseek-backend-asg`)** = The **bakery manager** watching the counter 24/7:
  * *"Rule: always keep at least `1` cookie (`Min=1`), up to `3` (`Max=3`), spread across ovens `2a`, `2b`, `2c`."*
  * If oven `2b` burns out or fails its ELB `/health` check → manager throws away the bad EC2 and immediately boots a fresh one from the Launch Template into `2a` or `2c`.
  * If customer rush pushes average CPU over `60%` → manager adds another EC2 (`Desired: 1 → 2`) and registers it into `voiceseek-backend-tg` automatically.

---

#### 2. Everything We Configured Across Launch Templates & ASGs

##### A. Launch Templates (`$0.00`)
* **`voiceseek-frontend-lt` (`lt-08e120b4ed216a2a8`), `voiceseek-backend-lt` (`lt-036f48c8aa0b1db03`), `voiceseek-dialer-lt` (`lt-03c31f07b1ae17f2c`):**
  * **AMI & Instance:** `ami-096aab03fcd2eeab9`, `t4g.micro` (AWS Graviton2 ARM64).
  * **No SSH Key Pair (`-`):** Zero SSH keys and zero port 22 inbound! All shell access uses **AWS SSM Session Manager** over PrivateLink.
  * **Metadata Hardening:** **IMDSv2 `Required` (`V2 only`)**, **`hop limit = 1`**, **`Allow tags in instance metadata = Enable`** — so `fetch-secrets.sh` and `bootstrap-instance.sh` can safely read the `Role` tag (`frontend` / `backend` / `dialer`) via IMDSv2 token without any SSRF risk.
  * **User-Data Script:** Thin 4-line S3 bootstrapper that downloads `<tier>/bootstrap-instance.sh` from `s3://voiceseek-prod-deploy-artifacts-043699392309` and executes it. Code changes never require rebuilding the Golden AMI!

##### B. Auto Scaling Groups (`voiceseek-frontend-asg`, `voiceseek-backend-asg`, `voiceseek-dialer-asg`)
* **Multi-AZ Private Placement:** `Private App 2a`, `2b`, `2c` with **`Balanced best effort`** — if 1 AZ has temporary `t4g.micro` capacity exhaustion (which actually happened to us once in `us-east-2b` at `07:22`!), ASG automatically retries in another healthy AZ (`us-east-2c`) instead of getting stuck!
* **Health Checks (`EC2, ELB` + `300s` Grace Period):**
  * **`EC2` alone** only checks if the Linux VM is powered on (useless if Node.js crashed!).
  * Turning on **`ELB` health checks** makes ASG terminate and replace any instance whose `/health` endpoint fails.
  * **`300s` Grace Period:** Gives `bootstrap-instance.sh` 5 full minutes to download from S3, extract, start `systemd` + Nginx, and pass 2 health checks before ASG is allowed to kill it as unhealthy.
* **Scaling Policy (`Target Tracking`, `Average CPU = 60%`, `Warmup = 180s`):**
  * Scales out fast when CPU > 60%; ignores newly booting instances for `180s` so noisy startup CPU doesn't trigger false cascading scale-outs!
* **Tags (`Tag new instances: No` on `Name`, `Yes` on `Environment/Project/Tier`):**
  * Keeps instance names cleanly set by the Launch Template (`voiceseek-backend-ec2`) instead of overwriting them with `voiceseek-backend-asg`.

---

#### 3. How Launch Templates & ASGs Are Used in Real-World Production

1. **Zero-Downtime Deployments (`Instance Refresh`):**
   * Instead of SSHing into running EC2s to run `git pull` (which drifts servers over time), immutable-infrastructure teams trigger an **ASG Instance Refresh** (`MinHealthyPercentage = 100%` or `50%`). ASG boots new instances pulling the latest `bundle.tar.gz` from S3, waits for ELB **`Healthy`**, then drains and terminates old instances!
2. **Mixed Instance Policies (On-Demand + Spot):**
   * Production ASGs often run `Base = 1` On-Demand (`Min=1`) for baseline availability and burst extra capacity (`2..10`) on **Spot instances** (`70%` cheaper) across multiple instance families (`t4g.micro`, `t4g.small`, `c7g.medium`).
3. **Warm Pools / Pre-Baked App AMIs:**
   * If `bootstrap-instance.sh` takes >2 minutes under heavy traffic spikes, teams bake the app artifact directly into a new AMI version in CI/CD (`lt v1 → v2`) or attach an **ASG Warm Pool** (`Stopped` instances) for sub-30-second scale-out.

---

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — ASG Uses a Service-Linked Role (`AWSServiceRoleForAutoScaling`) for KMS:**
  * Even if your EC2 IAM Role has KMS access, **EC2 instances are launched by the ASG Service-Linked Role**, NOT your EC2 role! If your Golden AMI has an encrypted EBS volume (`voiceseek-prod-kms`), you **must** add `AWSServiceRoleForAutoScaling` to the KMS Key Policy → **Key Users** — otherwise ASG fails silently with `Client.InvalidKMSKey.InvalidState`!
* **Gotcha 2 — Never Leave `HealthCheck` / `ReplaceUnhealthy` Suspended:**
  * Temporarily suspending `HealthCheck` and `ReplaceUnhealthy` on an ASG is a great emergency debugging trick (so ASG doesn't delete your failing box while you inspect `/var/log/voiceseek/*.log` via SSM!), **but you MUST remove them from `Suspended processes` afterward** or self-healing stays disabled!

---
---

## Q4: How do SSM Parameter Store, IMDSv2 `Role` Tags, RAM-only `tmpfs` Secrets, and Namecheap DNS Connect Everything Together in Live Production?

### Short Summary

In Steps 6–8, **SSM Parameter Store** became the glue that eliminated hardcoded URLs and manual config files across all 3 tiers. Together with **IMDSv2 `Role` tags**, **`/run/voiceseek/*.env` (`tmpfs`)**, and **Namecheap DNS**, a single Golden AMI (`ami-096aab03fcd2eeab9`) boots into **Frontend**, **Backend**, or **Dialer** automatically with zero hardcoded secrets on disk. *(See also [iam-kms-and-secrets-qna.md](./iam-kms-and-secrets-qna.md#q3-what-is-aws-ssm-parameter-store-how-does-it-work-explain-everything-we-configured-and-created-how-can-i-easily-understand-it-and-how-is-it-used-in-real-world-production) for Parameter Store fundamentals & pricing.)*

---

### Detailed Explanation

#### 1. End-to-End Request & Boot Flow (From User Browser to RDS/Valkey/Dialer)

```text
User Browser ──(HTTPS:443)──▶ Namecheap CNAME (voiceseek.shumon.site)
                                    │
                                    ▼
                        Public ALB (voiceseek-prod-alb + ACM cert + WAF)
                           ├── /api/v1/*, /webhooks/*, /socket.io/*, /health
                           │        ▼
                           │  voiceseek-backend-tg ──▶ Backend EC2 (:4000 Nginx → :4001 NestJS)
                           │                              ├── RDS PostgreSQL (:5432 TLS via aws-rds-global-bundle.pem)
                           │                              ├── ElastiCache Valkey (:6379 rediss://)
                           │                              └── DIALER_SERVICE_URL (from SSM /voiceseek/prod/dialer-url)
                           │                                       │
                           │                                       ▼
                           │                          Internal Dialer ALB (:8080)
                           │                                       ▼
                           │                          voiceseek-dialer-tg ──▶ Dialer EC2 (:8080 Go)
                           │
                           └── /* (Default)
                                    ▼
                              voiceseek-frontend-tg ──▶ Frontend EC2 (:3000 Nginx → :3001 Next.js)
                                                          └── NESTJS_API_URL (from SSM /voiceseek/prod/frontend/api-url)
```

#### 2. Why Two SSM Parameter Store Values Mattered So Much in Steps 7–8

| Parameter Name | Value | Who Reads It | Why It Saved Code Changes |
|---|---|---|---|
| **`/voiceseek/prod/dialer-url`** | `http://internal-voiceseek-dialer-internal-alb-612972291.us-east-2.elb.amazonaws.com:8080` | `voiceseek-backend-ec2` (`fetch-secrets.sh` → `DIALER_SERVICE_URL`) | Backend & Dialer no longer live on `localhost` (`docker-compose`). Putting the Internal ALB URL in SSM connected Backend → Dialer with zero Backend code edits! |
| **`/voiceseek/prod/frontend/api-url`** | Changed from `https://api.voiceseek.shumon.site` → **`https://voiceseek.shumon.site`** | `voiceseek-frontend-ec2` (`fetch-secrets.sh` → `NESTJS_API_URL`) | We switched from a separate `api.` subdomain to single-domain ALB path routing (`/api/v1/*`). Updating one SSM Parameter fixed Frontend's server proxy target cleanly! |
| **`/voiceseek/prod/cors-origin`**, **`log-level`**, **`dialer-concurrency`** | `https://voiceseek.shumon.site`, `info`, `50` | Backend & Dialer `fetch-secrets.sh` | Non-secret operational knobs live free in SSM `Standard` tier; secret passwords/keys (`voiceseek/prod/db`, `jwt`, `telephony`) stay KMS-encrypted in Secrets Manager. |

#### 3. How One Golden AMI Becomes 3 Different Apps (`IMDSv2 + tmpfs`)

1. EC2 boots from `ami-096aab03fcd2eeab9`.
2. User-Data runs `bootstrap-instance.sh`: fetches an **IMDSv2 session token**, reads `tags/instance/Role` (`frontend` | `backend` | `dialer`), and downloads `s3://.../voiceseek-prod-deploy-artifacts-043699392309/<tier>/bundle.tar.gz`.
3. `voiceseek-secrets.service` runs `/usr/local/bin/voiceseek-fetch-secrets.sh` **before** the app starts: pulls Secrets Manager + SSM parameters and writes `/run/voiceseek/<tier>.env` (`chmod 0640 root:voiceseek`) strictly onto **`tmpfs` (RAM)**.
4. Even if someone snapshots the EBS disk later, **zero plaintext DB passwords or JWT secrets exist on disk**.

---
---

## Q5: What Real-World Production Issues Did We Debug & Fix Live Today (`Step 7–8`), and Why Did Each One Happen?

Knowing how to debug real AWS & application failures is what separates senior cloud engineers from tutorial followers. Here are the **5 real bugs we diagnosed and solved live**:

| # | Exact Failure We Observed | True Root Cause | How We Fixed It & Production Takeaway |
|---|---|---|---|
| **1** | **Dialer ASG stayed at `0` instances:** `Client.InvalidKMSKey.InvalidState` | Golden AMI EBS volume is encrypted with `voiceseek-prod-kms`, and **`AWSServiceRoleForAutoScaling`** wasn't listed under KMS Key Users. | Added `AWSServiceRoleForAutoScaling` to `voiceseek-prod-kms` Key Users (`KMS → Key policy`). **Rule:** Any CMK-encrypted AMI used by ASG needs `AWSServiceRoleForAutoScaling` permission. |
| **2** | **Dialer `/health` returned `503`:** `"db":"disconnected"`, `no such host` | `fetch-secrets.sh` had a 1-letter RDS endpoint typo (`cza4oywc87wm` instead of `cza4eywc87wm`). | Fixed `fetch-secrets.sh` to **dynamically read `.host`, `.port`, `.dbname` from Secrets Manager (`voiceseek/prod/db`)** instead of hardcoding endpoints! |
| **3** | **Backend `/health` returned `"db":"disconnected"`:** `TlsConnectionError: self-signed certificate in certificate chain` *(even though Dialer Go connected fine!)* | Node `pg` v8.21 (`@prisma/adapter-pg`) treats `?sslmode=require` as strict CA verification and overrides `{ ssl: { rejectUnauthorized: false } }`, while Ubuntu lacked AWS's RDS Root CA bundle. Go `pgx` only checks encryption for `sslmode=require`. | Downloaded official **`https://truststore.pki.rds.amazonaws.com/global/global-bundle.pem`** to `/etc/ssl/certs/aws-rds-global-bundle.pem`, passed `sslrootcert=...` + `NODE_EXTRA_CA_CERTS=...` (`fetch-secrets.sh` commit `0bc9f48`). **Real TLS verification enabled!** |
| **4** | **`prisma migrate deploy` tried `localhost:5434` despite `source /run/voiceseek/backend.env`:** | Unquoted `DATABASE_URL=postgresql://...?sslmode=require&connection_limit=10`! `systemd` treats `&` literally, but **`bash source` interprets unquoted `&` as "run assignment in background"**, leaving `DATABASE_URL` empty in the shell! | Quoted `DATABASE_URL="..."` in `fetch-secrets.sh` so both `systemd EnvironmentFile=` and `bash source` parse `&` safely. |
| **5** | **`prisma migrate deploy` said `No migration found` + `voiceseek.shumon.site` gave `NXDOMAIN`:** | (a) `backend/prisma/migrations/20260617...` was never committed to Git (only `schema.prisma` was tracked).<br>(b) Namecheap CNAME still pointed to the **old deleted Fargate ALB** (`1014916095`) instead of the new EC2 ALB (`19195851`). | (a) Ran `./node_modules/.bin/prisma db push` in SSM to sync all tables from `schema.prisma` (`634ms`).<br>(b) Updated Namecheap CNAME to `voiceseek-prod-alb-19195851.us-east-2.elb.amazonaws.com` → **`HTTP/2 200` verified live!** |
