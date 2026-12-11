# EC2 Deployment Bundle Layout & Real-World CI/CD Builds — Concept Q&A

---

## Q1: In real-world production, does the `deploy/` folder (`systemd`, `nginx`, scripts) stay inside the app repo, and do teams build release `.tar.gz` bundles on a developer laptop like we did?

### Short Answer
1. **`deploy/` folder in the repo:** **Very common in startup / monorepo teams** (just like `docker/`), **with one rule:** compiled outputs like `deploy/ec2/dist/*.tar.gz` and `node_modules/` are **never committed to Git** (they go in `.gitignore` and live only in S3). Larger platform teams separate Terraform/Packer/OS configs into a separate `-infra` repo.
2. **Building on a developer laptop:** **NEVER in real production!** Running `package-ec2-bundle.sh` locally today was strictly our **pre-CI/CD bootstrap step** so we have real compiled artifacts in S3 before wiring **GitHub Actions OIDC CI/CD in Step 8**.

---

### 1. Where Does `deploy/` Live in Real Companies?

| Company Stage / Team Model | Where `systemd` / `nginx` / `Packer` / `Terraform` Live | Pros & Cons |
|---|---|---|
| **Startup / Product Monorepo** *(1–15 engineers)* | Inside the same app repo under `deploy/` or `infra/` alongside `docker/`, `backend/`, `frontend/` | One PR updates app code + Nginx route/systemd config together. Easy onboarding. |
| **Scale-Up / Platform Team** *(Dedicated SRE / DevOps)* | **Split across 2 repos:**<br>- App Repo (`voiceseek`): only app code + `.github/workflows/` + thin `appspec.yml` / start hooks.<br>- Infra Repo (`voiceseek-infra`): Terraform, Packer HCL, base `systemd` + CloudWatch Agent + Nginx templates. | Strict security separation (app devs cannot weaken IAM/WAF/KMS), clean audit trails, reusable across many services. |

> [!TIP]
> **Senior Engineer Nuance — Bake OS Plumbing vs. Ship App Code:**
> In mature pipelines, unchanging OS plumbing (`voiceseek-secrets.service`, `amazon-cloudwatch-agent.json`, base Nginx config) is baked **directly inside the Packer Golden AMI (Step 5)** so CI/CD release tarballs only ship the compiled app (`dist/`, `.next/`, Go `dialer` binary). We placed those runtime files inside `deploy/ec2/` right now so you can iterate cleanly in Steps 6–7 without re-baking your Golden AMI (`ami-096aab03fcd2eeab9`) on every Nginx or systemd tweak!

---

### 2. Why Real Production Never Builds on Developer Laptops

Building on a laptop fails in production for 4 reasons:
1. **"Works on my machine" drift:** Different OS (x86_64 NTFS laptop vs ARM64 Ubuntu EC2), different Node/Go patch versions, or dirty uncommitted local `.env` files accidentally slipping into a tarball.
2. **Cross-Architecture Native Addon Trap (`bcrypt`, `@prisma/client`, Next.js SWC):** Running `pnpm install` on an `x86_64` laptop compiles C++ `.node` bindings for `x86_64`, which crash on AWS Graviton `t4g` (`arm64`) EC2 with `Exec format error`.
3. **Security & Auditability:** Production S3 buckets (`voiceseek-prod-deploy-artifacts-*`) should never accept manual uploads from human laptops in normal operations — every deployed byte must trace back to an immutable Git commit SHA tested in CI.
4. **Speed:** Installing packages across NTFS locally took 15+ minutes, whereas **GitHub Actions `ubuntu-24.04-arm` runners** (native Linux `ext4` + cached `pnpm` store) build and package in **~60–90 seconds**.

---

### 3. What Real-World Production Does Instead (Our Step 8 Pipeline)

```
Developer: git push origin main
   │
   ▼
GitHub Actions (runs on native ARM64 runner: ubuntu-24.04-arm)
   ├─ 1. Run Jest / Vitest / Go unit tests & lint
   ├─ 2. Build Go Dialer (`CGO_ENABLED=0 GOOS=linux GOARCH=arm64`)
   ├─ 3. `pnpm install --frozen-lockfile` + `nest build` + `next build`
   ├─ 4. Package immutable versioned artifacts with native ARM64 `node_modules`:
   │      backend-<git_sha>.tar.gz, frontend-<git_sha>.tar.gz, dialer-<git_sha>.tar.gz
   ├─ 5. Authenticate to AWS via GitHub OIDC (short-lived STS role, ZERO stored keys!)
   ├─ 6. Upload artifacts to `s3://voiceseek-prod-deploy-artifacts-043699392309/releases/<git_sha>/`
   └─ 7. Trigger AWS CodeDeploy / ASG Instance Refresh (zero-downtime rolling deploy)
```

---

## Q2: What is used instead of GitHub Actions Runners in real-world production, and which CI/CD runner is most widely used?

### Short Answer: What Is #1 Most Used Today?
* **Overall Market #1 (Startups → Scale-ups → Modern Tech Companies):** **GitHub Actions** — starting with **GitHub-hosted runners** (`ubuntu-latest`, `ubuntu-24.04-arm`), and upgrading at scale to **Self-Hosted GitHub Runners running on AWS EC2 / EKS** (so you keep GitHub Actions YAML while getting private VPC access + 5–10× faster NVMe builds!).
* **#2 Enterprise / Private-VPC AWS Shops:** **GitLab CI/CD (GitLab Runners)** and **AWS CodePipeline + AWS CodeBuild**.

---

### Complete Real-World CI/CD Alternatives Table

| CI/CD Platform / Runner | Who Uses It Most | How It Works on AWS | Pros & Cons |
|---|---|---|---|
| **1. GitHub Actions (GitHub-Hosted)** | **#1 for startups & modern SaaS** | Ephemeral VMs run on GitHub/Azure cloud; authenticates to AWS via **OIDC** (`sts:AssumeRoleWithWebIdentity`). | Zero maintenance; slowest for huge monorepos; public IPs (cannot directly reach private RDS without VPC runner/SSM). |
| **2. Self-Hosted GitHub Runners on AWS (`RunsOn`, `CodeBuild Runner`, or EKS `ARC`)** | **High-growth AWS teams** | Same `.github/workflows/*.yml`, except jobs run on **your own EC2 Spot / CodeBuild / EKS pods inside your Private VPC**. | Full private VPC access (can run `prisma migrate deploy` directly against RDS!), local S3/NVMe cache, native `arm64`, up to **80–90% cheaper** at scale. |
| **3. AWS CodeBuild + AWS CodePipeline** | **Regulated enterprises, FinTech, GovCloud, strict AWS-only teams** | 100% AWS-managed build containers/EC2 inside `voiceseek-prod-vpc` (`Private App Subnets`). | Never leaves AWS network; IAM role built-in (no OIDC needed); slightly clunkier UI/YAML than GitHub Actions. |
| **4. GitLab CI/CD + GitLab Runners** | **Mid-to-large companies using GitLab** | GitLab Runner autoscaler spawns temporary EC2 Spot VMs or Kubernetes pods inside your VPC. | Best-in-class all-in-one DevSecOps + Terraform state/registry integration; requires running GitLab or SaaS runners. |
| **5. Buildkite** | **High-scale engineering orgs** *(Shopify, Canva, Rippling tier)* | SaaS orchestration UI + lightweight agent binary running on **your own EC2 Auto Scaling / Spot fleet**. | Insane build speed, elastic EC2 Spot scaling, zero source code ever leaves your VPC; paid SaaS per user. |
| **6. Jenkins** | **Older banks / legacy enterprises** | Self-managed Java controller + EC2/K8s worker agents. | Infinite plugins & legacy momentum; heavy ops burden (upgrades, plugin breakage, security CVEs). |

---

### Principal-Level Decision Rule: When to Leave Default GitHub-Hosted Runners?
1. **Stay on GitHub-hosted (`ubuntu-24.04-arm` + OIDC)** while small/mid-size (`<20` devs) — zero runner maintenance, and trigger DB migrations securely via **AWS SSM `SendCommand`**.
2. **Switch to Self-Hosted (`RunsOn` / `CodeBuild-backed GitHub Runner` / `ARC` on EKS)** as soon as:
   - Your `pnpm` / Docker / Go builds exceed **5–10 minutes** or bill >`$200/mo`, **OR**
   - CI/CD must connect directly to **private VPC resources** (`voiceseek-prod-db` or internal registries) without opening public access!

---

## Q3: If I don't want to use GitHub Actions, should I use `AWS CodePipeline` or `Jenkins` for this EC2 production setup?

### Short Answer
* **Use `AWS CodePipeline` (+ `AWS CodeBuild` + `CodeDeploy` / `ASG Instance Refresh`)** — **NOT Jenkins** for a greenfield AWS EC2 architecture!

---

### Why `AWS CodePipeline + CodeBuild` Beats `Jenkins` Here

| Factor | `AWS CodePipeline + CodeBuild` (Winner) | `Jenkins` (Legacy Choice) |
|---|---|---|
| **Server Maintenance** | **Serverless / Zero OS ops.** Nothing runs idle at 3 AM. You never patch Java, OS, or Jenkins plugins. | **Self-hosted EC2 server 24/7.** Must patch OS, monitor disk/RAM, upgrade Jenkins core, and survive broken plugin updates + security CVEs. |
| **Security & IAM** | **Native IAM Roles + KMS.** CodeBuild runs inside your `voiceseek-prod-private-app-*` subnets with short-lived IAM credentials — zero long-lived access keys stored anywhere. | **Static credential risk.** You must manage Jenkins's internal credential vault, lock down the Jenkins web UI, and rotate keys manually. |
| **ARM64 Graviton Builds** | **Native ARM64 (`aws/codebuild/amazonlinux-aarch64-standard`)** out of the box — builds `bcrypt`, `@prisma/client`, Next.js SWC, and Go natively for `t4g.micro`! | Must manually provision & maintain separate ARM64 Jenkins agent EC2 nodes. |
| **VPC Access to RDS** | **Built-in VPC option** runs `prisma migrate deploy` directly against private `voiceseek-prod-db` with zero bastion host or public DB IP. | Only reaches private RDS if Jenkins itself sits inside your VPC (expanding blast radius!). |
| **Cost** | **Pay per build minute** (first `100` min/mo Free Tier; `$1/mo` per active pipeline after 30 days). | Pays `24/7` for the Jenkins controller EC2 + EBS + ALB/VPN even when nobody deploys. |

---

### When Do Companies Still Use `Jenkins`?
* Almost exclusively in **legacy enterprises** (large banks, telecoms, government/on-prem hybrid data centers) that already invested 8–10 years writing hundreds of `Jenkinsfile` Groovy pipelines and haven't migrated yet — **never** recommended for a new AWS cloud build unless required by an existing enterprise mandate.
* *(Interview tip: Mention that you prefer **AWS CodePipeline + CodeBuild** or **GitHub Actions OIDC / RunsOn** over self-hosted Jenkins because serverless runners eliminate 24/7 controller patching, plugin CVE drift, and static credential sprawl.)*

---

## Q4: Explain `/mnt/D/acoscale-company/voiceseek/deploy/` and every file inside it — why did we build 3 separate app bundles (`frontend`, `backend`, `dialer`), how can I easily understand it, and how will we use it?

### 1. Easy Analogy: Think of `Golden AMI` + `deploy/ec2/` Like a Smartphone + Apps!
* **Your Golden AMI (`ami-096aab03fcd2eeab9`, Step 5)** = **A brand-new factory-fresh iPhone/Android OS**: it already has the operating system (Ubuntu 24.04), Node.js 22 runtime, Nginx web server, AWS CLI v2, and CloudWatch monitoring pre-installed — **but NONE of your actual VoiceSeek app code yet**.
* **Your `deploy/ec2/` release bundles in S3 (`frontend.tar.gz`, `backend.tar.gz`, `dialer.tar.gz`)** = **The 3 App Store install packages** downloaded onto each server when it boots in Step 7!
* **Why 3 separate `.tar.gz` bundles instead of 1 giant bundle?**
  Remember Step 2 & Step 3 (**Zero-Trust Tier Separation**):
  1. **Frontend EC2 (`voiceseek-frontend-ec2-role`)** has **ZERO Secrets Manager access** and cannot touch RDS or Valkey. It only downloads `frontend.tar.gz`.
  2. **Backend EC2 (`voiceseek-backend-ec2-role`)** handles NestJS API + JWT + BullMQ + Socket.IO + S3 media. It only downloads `backend.tar.gz`.
  3. **Dialer EC2 (`voiceseek-dialer-ec2-role`)** runs your ultra-fast Go concurrency engine (`no JWT secret!`) behind the Internal ALB. It only downloads `dialer.tar.gz`.
  Each tier scales independently (e.g., 4 Frontend servers during marketing spikes, 3 Dialer servers during call campaigns) and isolates blast radius!

---

### 2. Every File Inside `deploy/ec2/` Explained Simply

| Folder / File | What It Does in Plain English |
|---|---|
| `scripts/package-ec2-bundle.sh` | **The Packer/Builder:** Compiles Go Dialer (`linux/arm64` binary), NestJS Backend (`dist/` + `prisma/`), and Next.js Frontend (`.next/` baked with `https://voiceseek.shumon.site`), bundles each with `deploy-runtime/` configs, and writes `dialer.tar.gz`, `backend.tar.gz`, and `frontend.tar.gz` into `deploy/ec2/dist/`. |
| `scripts/bootstrap-instance.sh` | **The First-Boot Installer (User-Data):** Runs automatically when an EC2 server boots in Step 7. Downloads `<tier>.tar.gz` from S3 (`voiceseek-prod-deploy-artifacts-043699392309`), installs `systemd` + Nginx + CloudWatch configs, installs native `arm64` `node_modules` via `pnpm`, and starts the app. |
| `scripts/fetch-secrets.sh` | **The RAM-Only Secret Loader:** Calls IMDSv2 to check `Role` tag (`frontend` \| `backend` \| `dialer`), reads Secrets Manager (`voiceseek/prod/db`, `jwt`, `telephony`) + SSM Parameters (`/voiceseek/prod/*`), and writes `/run/voiceseek/<tier>.env` into **RAM-only `tmpfs`** (zero passwords saved to disk!). |
| `systemd/voiceseek-secrets.service` | **The Boot Pre-Runner:** Runs `fetch-secrets.sh` *before* Node.js or Go starts so `/run/voiceseek/*.env` is ready in RAM. |
| `systemd/voiceseek-frontend.service`<br>`systemd/voiceseek-backend.service`<br>`systemd/voiceseek-dialer.service` | **The Process Managers (replaces `docker run` / `PM2`):** Run `next start` (`127.0.0.1:3001`), `node dist/.../main.js` (`127.0.0.1:4001`), and Go `./dialer` (`:8080`) under locked-down non-login user `voiceseek` with automatic crash restart (`Restart=always`) and OS hardening (`ProtectSystem=strict`, `NoNewPrivileges=true`). |
| `nginx/voiceseek-frontend.conf`<br>`nginx/voiceseek-backend.conf` | **The Local Traffic Shields:** Listen on SG ports **`:3000`** (`frontend`) and **`:4000`** (`backend`), handle gzip, cache `/_next/static/`, buffer slow clients away from Node's event loop, and forward WebSocket `Upgrade` headers for **`/socket.io/`**. |
| `cloudwatch/amazon-cloudwatch-agent.json` | **The Telemetry Shipper:** Tails `/var/log/voiceseek/*.log` + `/var/log/nginx/error.log` and collects EC2 RAM & disk % metrics straight to CloudWatch over your private VPC Endpoints. |

---

### 3. How We Will Use It in Steps 7, 8 & 9
1. **End of Step 6 (`Next`):** Upload `deploy/ec2/dist/*` into your S3 bucket **`voiceseek-prod-deploy-artifacts-043699392309`** (`releases/current/`).
2. **Step 7 (`Launch Templates, ALB & ASGs`):** Each tier's Launch Template boots from Golden AMI **`ami-096aab03fcd2eeab9`** with a tiny 3-line User-Data script that pulls `bootstrap-instance.sh` from S3 and starts that tier cleanly in ~60 seconds!
3. **Step 8 (`CI/CD`):** Replace manual local builds with **`AWS CodePipeline + CodeBuild`** (or GitHub Actions) pushing new `.tar.gz` bundles to S3 and triggering zero-downtime rolling updates.
