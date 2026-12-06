# VoiceSeek AWS EC2 Production Deployment & Complete Runbook

**Region:** US East (Ohio) — `us-east-2`  
**AWS Account ID:** `043699392309`  
**Target Domain:** `https://voiceseek.shumon.site` (DNS on Namecheap)  
**Repository:** `acoscale/voiceseek` (Private GitHub Repo)  
**Server OS:** Ubuntu Server 24.04 LTS (`t3.small` 2 GB RAM + 2 GB Swap, or `t3.medium` 4 GB RAM, `25 GiB gp3`)  
**Application Stack (Single-Host Docker Compose + Nginx + Certbot SSL):**
* **Nginx Reverse Proxy** (`:80` → `301` redirect to `:443` HTTPS)
* **Next.js Frontend & BFF Auth Proxy** (`127.0.0.1:8000` → container `:3000`, handles `/`, `/api/auth/*`, `/api/calls/*`, etc.)
* **NestJS Backend API + Socket.IO** (`127.0.0.1:8010` → container `:4000`, handles `/api/v1/*`, `/webhooks/*`, `/socket.io/*`, `/health`)
* **Go Power Dialer Service** (`127.0.0.1:8020` → container `:8080`, internal `http://dialer:8080`)
* **PostgreSQL 15** (`postgres:15-alpine`, Docker internal `postgres:5432`)
* **Redis 7** (`redis:7-alpine`, Docker internal `redis:6379`)

---

## Master EC2 Deployment Tracker

| Step | Phase | Sub-Parts | Status |
| :--- | :--- | :--- | :--- |
| **Step 1** | Launch Ubuntu EC2 Instance & Security Group | 4 sub-parts (1.1 – 1.4) | **PENDING** |
| **Step 2** | Connect via SSH & Configure Swap + Firewall (UFW) | 3 sub-parts (2.1 – 2.3) | **PENDING** |
| **Step 3** | Install Docker, Docker Compose, Nginx & Certbot | 3 sub-parts (3.1 – 3.3) | **PENDING** |
| **Step 4** | Connect Private GitHub Repo (`acoscale/voiceseek`) via Deploy Key | 2 sub-parts (4.1 – 4.2) | **PENDING** |
| **Step 5** | Configure Production Secrets & Compose Overrides | 3 sub-parts (5.1 – 5.3) | **PENDING** |
| **Step 6** | Build & Boot All Containers + Run Prisma Migrations | 3 sub-parts (6.1 – 6.3) | **PENDING** |
| **Step 7** | Point Namecheap DNS (`voiceseek.shumon.site`) to EC2 | 2 sub-parts (7.1 – 7.2) | **PENDING** |
| **Step 8** | Configure Nginx Reverse Proxy (BFF + API + WebSockets) | 3 sub-parts (8.1 – 8.3) | **PENDING** |
| **Step 9** | Enable Free HTTPS (Let's Encrypt Certbot) & Verify Live | 3 sub-parts (9.1 – 9.3) | **PENDING** |
| **Step 10** | Day-2 Operations (CI/CD Auto-Deploy, Backups & Cost Controls) | 3 sub-parts (10.1 – 10.3) | **OPTIONAL** |

---

## Architecture & Routing Overview (Why EC2 Routing Differs From Basic Paths)

Based on VoiceSeek's actual Next.js BFF cookie proxy (`frontend/src/lib/proxy.ts` and `frontend/src/app/api/*`):
* Browser login/auth/resource calls hit Next.js Route Handlers (`/api/auth/login`, `/api/auth/ws-token`, `/api/calls`, etc.) so Next.js can manage `httpOnly` cookies and forward internally to `NESTJS_API_URL=http://backend:4000`.
* Direct NestJS routes live at `/api/v1/*` (e.g., Swagger `/api/v1/docs`, CSV export), `/webhooks/*` (Twilio/Telnyx/Stripe webhooks), and `/socket.io/*` (Socket.IO WebSockets).

Therefore, **Nginx** on EC2 routes traffic like this:

```text
Internet (:443 HTTPS)
  │
  ├── /api/v1/*    ──► NestJS Backend (127.0.0.1:8010)
  ├── /webhooks/*  ──► NestJS Backend (127.0.0.1:8010)
  ├── /socket.io/* ──► NestJS Socket.IO WebSockets (127.0.0.1:8010, Upgrade headers)
  └── /* (incl. /api/auth/*, /api/calls/*) ──► Next.js Frontend + BFF (127.0.0.1:8000)
                                                    │ (Docker network)
                                                    ├──► backend:4000 ──► dialer:8080
                                                    └──► postgres:5432 & redis:6379
```

---

## Step-by-Step Manual Setup Guide

### Step 1: Launch Ubuntu EC2 Instance & Security Group
**Goal:** Provision a single Ubuntu server inside your Default VPC with enough RAM/disk for Docker builds and lock down ports to only `22` (SSH from your IP), `80` (HTTP), and `443` (HTTPS).

* **Sub-part 1.1 — Open EC2 Launch Wizard (`us-east-2`):**
  1. Open **AWS Console**, verify top-right region is **US East (Ohio) `us-east-2`**.
  2. Search **`EC2`** (`Alt+S`) → **Instances** → click **Launch instances**.
  3. Set **Name:** `voiceseek-ec2`.
* **Sub-part 1.2 — Choose OS Image, Size & Storage:**
  1. **AMI:** **Ubuntu** → **Ubuntu Server 24.04 LTS (HVM)**, `64-bit (x86)`.
  2. **Instance type:** **`t3.small`** (2 vCPU, 2 GiB RAM — add 2 GB swap in Step 2) or **`t3.medium`** (2 vCPU, 4 GiB RAM — fastest Docker builds). *(Avoid 1 GiB `micro` instances because `pnpm build` for Next.js/NestJS runs out of RAM.)*
  3. **Storage:** Change `8 GiB` → **`25 GiB` `gp3`** *(Docker base images, build layers, and Postgres data need ~15–20 GB)*.
* **Sub-part 1.3 — Create SSH Key Pair:**
  1. Under **Key pair (login)**, click **Create new key pair**.
  2. **Key pair name:** `voiceseek-ec2-key` | **Type:** `RSA` | **Format:** `.pem`.
  3. Save the downloaded `voiceseek-ec2-key.pem` file into `~/.ssh/`.
* **Sub-part 1.4 — Configure Networking & Security Group (`voiceseek-ec2-sg`):**
  1. **VPC:** Default VPC (`vpc-0c080b001109cbbe6`) | **Auto-assign public IP:** `Enable`.
  2. **Firewall (security groups):** Create security group **`voiceseek-ec2-sg`** with **3 Inbound rules**:
     * `SSH` (TCP `22`) → Source: **My IP**
     * `HTTP` (TCP `80`) → Source: **Anywhere (`0.0.0.0/0`)**
     * `HTTPS` (TCP `443`) → Source: **Anywhere (`0.0.0.0/0`)**
  3. Click **Launch instance**, wait until Status is **Running** (`2/2 checks passed`), and copy its **Public IPv4 address** (or assign a free Elastic IP later — free while attached to a running instance!).

---

### Step 2: Connect via SSH & Prepare Ubuntu (Swap + UFW + Updates)
**Goal:** Log in to the server, add a 2 GB swap file so Docker builds never OOM-crash, and enable Ubuntu's firewall.

* **Sub-part 2.1 — SSH Into Your EC2 Instance (From Local Terminal):**
  ```bash
  mv ~/Downloads/voiceseek-ec2-key.pem ~/.ssh/voiceseek-ec2-key.pem
  chmod 400 ~/.ssh/voiceseek-ec2-key.pem
  ssh -i ~/.ssh/voiceseek-ec2-key.pem ubuntu@<EC2_PUBLIC_IP>
  ```
* **Sub-part 2.2 — Update System & Create 2 GB Swap File (On EC2):**
  ```bash
  sudo apt update && sudo apt upgrade -y
  sudo fallocate -l 2G /swapfile
  sudo chmod 600 /swapfile
  sudo mkswap /swapfile
  sudo swapon /swapfile
  echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab
  free -h
  ```
* **Sub-part 2.3 — Enable UFW Host Firewall (On EC2):**
  ```bash
  sudo ufw allow OpenSSH
  sudo ufw allow 'Nginx Full'
  sudo ufw --force enable
  sudo ufw status
  ```

---

### Step 3: Install Docker, Docker Compose, Nginx & Certbot
**Goal:** Install official Docker Engine + Compose v2 plugin and Nginx + Certbot for TLS termination.

* **Sub-part 3.1 — Install Docker Engine & Docker Compose Plugin:**
  ```bash
  curl -fsSL https://get.docker.com | sudo sh
  sudo usermod -aG docker ubuntu
  newgrp docker
  docker --version
  docker compose version
  ```
* **Sub-part 3.2 — Install Nginx & Certbot:**
  ```bash
  sudo apt install -y nginx certbot python3-certbot-nginx git
  sudo systemctl enable nginx
  sudo systemctl start nginx
  ```
* **Sub-part 3.3 — Verify Nginx Default Page:**
  * Visit `http://<EC2_PUBLIC_IP>` in your browser — you should see **"Welcome to nginx!"**.

---

### Step 4: Connect Private GitHub Repo (`acoscale/voiceseek`) & Clone Code
**Goal:** Pull your private repository securely onto `/opt/voiceseek` (or `~/voiceseek`) using a read-only GitHub Deploy Key.

* **Sub-part 4.1 — Generate SSH Deploy Key on EC2:**
  ```bash
  ssh-keygen -t ed25519 -C "voiceseek-ec2-deploy" -f ~/.ssh/github_deploy -N ""
  cat ~/.ssh/github_deploy.pub
  ```
  1. Copy the printed `ssh-ed25519 ...` public key.
  2. Open **GitHub → `acoscale/voiceseek` → Settings → Deploy keys → Add deploy key**.
  3. Title: `voiceseek-ec2`, paste the key, leave **Allow write access** unchecked → click **Add key**.
  4. Configure SSH on EC2 to use this key for GitHub:
     ```bash
     cat <<'EOF' >> ~/.ssh/config
     Host github.com
       IdentityFile ~/.ssh/github_deploy
       IdentitiesOnly yes
     EOF
     chmod 600 ~/.ssh/config
     ```
* **Sub-part 4.2 — Clone the Repository:**
  ```bash
  sudo mkdir -p /opt/voiceseek
  sudo chown ubuntu:ubuntu /opt/voiceseek
  git clone git@github.com:acoscale/voiceseek.git /opt/voiceseek
  cd /opt/voiceseek
  ```

---

### Step 5: Configure Production Secrets & Docker Compose Override
**Goal:** Keep local `docker-compose.yml` untouched while creating a production `.env` and `docker-compose.prod.yml` override on EC2 with strong passwords, `127.0.0.1`-bound ports (hidden behind Nginx), and production `https://voiceseek.shumon.site` build args.

* **Sub-part 5.1 — Generate Strong Production Secrets (On EC2):**
  ```bash
  cd /opt/voiceseek
  echo "POSTGRES_PASSWORD=$(openssl rand -hex 24)"
  echo "JWT_ACCESS_SECRET=$(openssl rand -hex 32)"
  echo "JWT_REFRESH_SECRET=$(openssl rand -hex 32)"
  echo "INTERNAL_API_KEY=$(openssl rand -hex 32)"
  ```
* **Sub-part 5.2 — Create `/opt/voiceseek/.env`:**
  ```bash
  cat <<'EOF' > /opt/voiceseek/.env
  # Database & Internal Auth (replace with generated values from 5.1)
  POSTGRES_USER=postgres
  POSTGRES_PASSWORD=<GENERATED_POSTGRES_PASSWORD>
  POSTGRES_DB=voiceseek

  JWT_ACCESS_SECRET=<GENERATED_JWT_ACCESS_SECRET>
  JWT_REFRESH_SECRET=<GENERATED_JWT_REFRESH_SECRET>
  INTERNAL_API_KEY=<GENERATED_INTERNAL_API_KEY>

  # Telephony / AI / Billing (fill when ready)
  TELEPHONY_PROVIDER=twilio
  TWILIO_ACCOUNT_SID=
  TWILIO_AUTH_TOKEN=
  TELNYX_API_KEY=
  TELNYX_PUBLIC_KEY=
  TELNYX_CONNECTION_ID=
  OPENAI_API_KEY=
  STRIPE_SECRET_KEY=
  STRIPE_WEBHOOK_SECRET=
  EOF
  chmod 600 /opt/voiceseek/.env
  ```
* **Sub-part 5.3 — Create `/opt/voiceseek/docker-compose.prod.yml`:**
  > **Why a separate override file?**  
  > It binds ports strictly to `127.0.0.1` (so external traffic can ONLY enter via Nginx HTTPS), disables `pgadmin` in production, sets `NODE_ENV=production` and `CORS_ORIGIN=https://voiceseek.shumon.site`, and passes production `https://` / `wss://` build args to Next.js.

  ```yaml
  services:
    postgres:
      ports: !reset []
      environment:
        POSTGRES_DB: ${POSTGRES_DB}
        POSTGRES_USER: ${POSTGRES_USER}
        POSTGRES_PASSWORD: ${POSTGRES_PASSWORD}
      restart: unless-stopped

    redis:
      ports: !reset []
      restart: unless-stopped

    dialer:
      ports: !reset
        - "127.0.0.1:8020:8080"
      environment:
        - PORT=8080
        - NODE_ENV=production
        - DATABASE_URL=postgresql://${POSTGRES_USER}:${POSTGRES_PASSWORD}@postgres:5432/${POSTGRES_DB}
        - REDIS_URL=redis://redis:6379
        - TELEPHONY_PROVIDER=${TELEPHONY_PROVIDER:-twilio}
        - TELNYX_API_KEY=${TELNYX_API_KEY:-}
        - TELNYX_CONNECTION_ID=${TELNYX_CONNECTION_ID:-}
        - TWILIO_ACCOUNT_SID=${TWILIO_ACCOUNT_SID:-}
        - TWILIO_AUTH_TOKEN=${TWILIO_AUTH_TOKEN:-}
        - NESTJS_CALLBACK_URL=http://backend:4000
        - INTERNAL_API_KEY=${INTERNAL_API_KEY}

    backend:
      ports: !reset
        - "127.0.0.1:8010:4000"
      environment:
        - NODE_ENV=production
        - PORT=4000
        - DATABASE_URL=postgresql://${POSTGRES_USER}:${POSTGRES_PASSWORD}@postgres:5432/${POSTGRES_DB}
        - REDIS_URL=redis://redis:6379
        - DIALER_SERVICE_URL=http://dialer:8080
        - API_BASE_URL=https://voiceseek.shumon.site
        - CORS_ORIGIN=https://voiceseek.shumon.site
        - TELEPHONY_PROVIDER=${TELEPHONY_PROVIDER:-twilio}
        - TELNYX_API_KEY=${TELNYX_API_KEY:-}
        - TELNYX_PUBLIC_KEY=${TELNYX_PUBLIC_KEY:-}
        - TELNYX_CONNECTION_ID=${TELNYX_CONNECTION_ID:-}
        - TWILIO_ACCOUNT_SID=${TWILIO_ACCOUNT_SID:-}
        - TWILIO_AUTH_TOKEN=${TWILIO_AUTH_TOKEN:-}
        - INTERNAL_API_KEY=${INTERNAL_API_KEY}
        - JWT_ACCESS_SECRET=${JWT_ACCESS_SECRET}
        - JWT_REFRESH_SECRET=${JWT_REFRESH_SECRET}

    frontend:
      build:
        args:
          - NEXT_PUBLIC_APP_URL=https://voiceseek.shumon.site
          - NEXT_PUBLIC_API_URL=https://voiceseek.shumon.site
          - NEXT_PUBLIC_WS_URL=wss://voiceseek.shumon.site
      ports: !reset
        - "127.0.0.1:8000:3000"
      environment:
        - NODE_ENV=production
        - NEXT_PUBLIC_APP_URL=https://voiceseek.shumon.site
        - NEXT_PUBLIC_API_URL=https://voiceseek.shumon.site
        - NEXT_PUBLIC_WS_URL=wss://voiceseek.shumon.site
        - NESTJS_API_URL=http://backend:4000

    pgadmin:
      profiles: ["debug"]
  ```

---

### Step 6: Build, Start Containers & Run Prisma Database Migrations
**Goal:** Build all Docker images on EC2, launch PostgreSQL, Redis, Go Dialer, NestJS, and Next.js, and initialize the PostgreSQL schema.

* **Sub-part 6.1 — Build & Start Production Stack:**
  ```bash
  cd /opt/voiceseek
  docker compose -f docker-compose.yml -f docker-compose.prod.yml up -d --build
  docker compose -f docker-compose.yml -f docker-compose.prod.yml ps
  ```
* **Sub-part 6.2 — Run Prisma Migrations (and Optional Seed):**
  ```bash
  docker compose -f docker-compose.yml -f docker-compose.prod.yml exec backend \
    ./node_modules/.bin/prisma migrate deploy
  ```
* **Sub-part 6.3 — Verify Local Container Health on EC2:**
  ```bash
  curl -s http://127.0.0.1:8010/health
  curl -s http://127.0.0.1:8020/health
  curl -sI http://127.0.0.1:8000 | head -n 5
  ```
  * All 3 should respond (`200 OK` / `status: "ok"`). Check logs anytime with `docker compose -f docker-compose.yml -f docker-compose.prod.yml logs -f backend`.

---

### Step 7: Point Namecheap DNS (`voiceseek.shumon.site`) to EC2
**Goal:** Map your subdomain to your EC2 public IP so Let's Encrypt can verify domain ownership and issue a free SSL certificate.

* **Sub-part 7.1 — (Recommended) Attach a Free Elastic IP to `voiceseek-ec2`:**
  * Without an Elastic IP, stopping and starting EC2 later assigns a new Public IPv4 address.
  * An Elastic IP is **$0.00/hr while attached to a running EC2 instance** (note: AWS charges ~$0.005/hr only when the instance is *stopped* and the EIP sits idle).
  * **EC2 → Network & Security → Elastic IPs → Allocate Elastic IP address → Actions → Associate Elastic IP address → select `voiceseek-ec2`**.
* **Sub-part 7.2 — Add `A Record` in Namecheap:**
  1. Open **Namecheap → Domain List → Manage (`shumon.site`) → Advanced DNS**.
  2. Delete any leftover `voiceseek` CNAME pointing to the old Fargate ALB.
  3. Click **Add New Record**:
     * **Type:** `A Record`
     * **Host:** `voiceseek`
     * **Value:** `<EC2_PUBLIC_IP>`
     * **TTL:** `1 min` (or `Automatic`)
  4. Verify propagation from your terminal:
     ```bash
     dig +short A voiceseek.shumon.site
     ```

---

### Step 8: Configure Nginx Reverse Proxy
**Goal:** Expose Next.js, NestJS REST/Swagger/webhooks, and Socket.IO WebSockets cleanly over `voiceseek.shumon.site`.

* **Sub-part 8.1 — Create Nginx Site Config (`/etc/nginx/sites-available/voiceseek`):**
  ```bash
  sudo tee /etc/nginx/sites-available/voiceseek > /dev/null <<'EOF'
  server {
      listen 80;
      server_name voiceseek.shumon.site;

      client_max_body_size 25M;

      # Direct NestJS REST API v1 (Swagger docs, exports, direct API clients)
      location /api/v1/ {
          proxy_pass http://127.0.0.1:8010;
          proxy_http_version 1.1;
          proxy_set_header Host $host;
          proxy_set_header X-Real-IP $remote_addr;
          proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
          proxy_set_header X-Forwarded-Proto $scheme;
      }

      # Telephony & Stripe Webhooks -> NestJS
      location /webhooks/ {
          proxy_pass http://127.0.0.1:8010;
          proxy_http_version 1.1;
          proxy_set_header Host $host;
          proxy_set_header X-Real-IP $remote_addr;
          proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
          proxy_set_header X-Forwarded-Proto $scheme;
      }

      # Socket.IO WebSockets -> NestJS
      location /socket.io/ {
          proxy_pass http://127.0.0.1:8010;
          proxy_http_version 1.1;
          proxy_set_header Upgrade $http_upgrade;
          proxy_set_header Connection "upgrade";
          proxy_set_header Host $host;
          proxy_set_header X-Real-IP $remote_addr;
          proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
          proxy_set_header X-Forwarded-Proto $scheme;
          proxy_read_timeout 86400s;
      }

      # Next.js Frontend + Next.js BFF (/api/auth/*, /api/calls/*, etc.)
      location / {
          proxy_pass http://127.0.0.1:8000;
          proxy_http_version 1.1;
          proxy_set_header Upgrade $http_upgrade;
          proxy_set_header Connection "upgrade";
          proxy_set_header Host $host;
          proxy_set_header X-Real-IP $remote_addr;
          proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
          proxy_set_header X-Forwarded-Proto $scheme;
      }
  }
  EOF
  ```
* **Sub-part 8.2 — Enable Site & Remove Default Welcome Config:**
  ```bash
  sudo ln -sf /etc/nginx/sites-available/voiceseek /etc/nginx/sites-enabled/voiceseek
  sudo rm -f /etc/nginx/sites-enabled/default
  sudo nginx -t
  sudo systemctl reload nginx
  ```
* **Sub-part 8.3 — Verify HTTP Routing Before SSL:**
  * Open `http://voiceseek.shumon.site` and `http://voiceseek.shumon.site/api/v1/docs` in your browser.

---

### Step 9: Issue Free SSL Certificate (Let's Encrypt) & Verify Production
**Goal:** Automatically enable HTTPS (`443`), HTTP → HTTPS `301` redirect, and 90-day auto-renewal.

* **Sub-part 9.1 — Run Certbot:**
  ```bash
  sudo certbot --nginx -d voiceseek.shumon.site
  ```
  * Enter your email, accept Terms of Service, and choose **Redirect HTTP to HTTPS** (default in modern Certbot).
* **Sub-part 9.2 — Verify Auto-Renewal Timer:**
  ```bash
  sudo systemctl status certbot.timer
  sudo certbot renew --dry-run
  ```
* **Sub-part 9.3 — End-to-End Live Verification:**
  * Open `https://voiceseek.shumon.site` (valid padlock, Next.js renders)
  * Open `https://voiceseek.shumon.site/api/v1/docs` (Swagger UI loads)
  * Test **Sign Up / Sign In** (verifies Next.js `/api/auth/*` BFF → NestJS → PostgreSQL Prisma tables → `httpOnly` cookie → Socket.IO WebSocket connection!)

---

### Step 10: Day-2 Operations (Manual/Auto Redeploy, Backups & Cost Controls)

* **Sub-part 10.1 — Manual 3-Command Redeploy After Code Updates:**
  ```bash
  cd /opt/voiceseek
  git pull origin main
  docker compose -f docker-compose.yml -f docker-compose.prod.yml up -d --build
  docker image prune -f
  ```
* **Sub-part 10.2 — Optional GitHub Actions Auto-Deploy via SSH:**
  * Replace the old ECS `.github/workflows/deploy.yml` with an SSH deploy action (`appleboy/ssh-action`) using `EC2_HOST`, `EC2_USER=ubuntu`, and `EC2_SSH_KEY` stored in GitHub Repository Secrets, running `cd /opt/voiceseek && git pull origin main && docker compose -f docker-compose.yml -f docker-compose.prod.yml up -d --build && docker compose -f docker-compose.yml -f docker-compose.prod.yml exec -T backend ./node_modules/.bin/prisma migrate deploy`.
* **Sub-part 10.3 — Automated PostgreSQL Backup & Cost Controls:**
  * **Quick DB backup:**
    ```bash
    docker compose -f docker-compose.yml -f docker-compose.prod.yml exec -T postgres \
      pg_dump -U postgres voiceseek > ~/voiceseek_backup_$(date +%F).sql
    ```
  * **Pause EC2 compute when not coding/testing:**
    * AWS Console → **EC2 → Instances → `voiceseek-ec2` → Instance state → Stop instance** (compute drops to `$0/hr`; only 25 GB gp3 EBS ~$2/month + stopped Elastic IP ~$3.65/month remain, or release the EIP when stopped and update DNS on restart).
    * **Never run `Terminate instance`** unless you want to permanently delete the server and its local PostgreSQL volume!
