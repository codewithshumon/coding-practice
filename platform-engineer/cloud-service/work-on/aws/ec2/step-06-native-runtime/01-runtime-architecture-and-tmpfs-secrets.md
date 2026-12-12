# Step 6 — Mini-Step 6.1: Native EC2 Runtime Architecture, `tmpfs` RAM-Only Secrets & Collect Endpoints

## Goal
Design and verify the **No-Docker production runtime layer** (`systemd` + RAM-only `/run/voiceseek/*.env` on `tmpfs` + Nginx + CloudWatch Agent) that your **Golden AMI (`ami-096aab03fcd2eeab9`)** instances execute on boot in **Step 7**, and collect your live **ElastiCache Valkey endpoint** so every service config has exact production addresses.

---

## How Real-World "Traditional EC2 (No Docker)" Works at Boot

```
EC2 Instance Boots from Golden AMI (ami-096aab03fcd2eeab9)
  │  (Ubuntu 24.04 ARM64, Node.js 22.24.0, Nginx, AWS CLI v2, CW Agent pre-baked!)
  ▼
1. systemd mounts /run/voiceseek on RAM-only tmpfs (/etc/tmpfiles.d/voiceseek.conf)
  ▼
2. voiceseek-secrets.service (systemd oneshot, runs BEFORE app units)
     ├─ Uses IMDSv2 Instance Profile Role (frontend / backend / dialer)
     ├─ Fetches Secrets Manager JSON (voiceseek/prod/db, jwt, telephony)
     ├─ Fetches SSM Parameter Store (/voiceseek/prod/*)
     └─ Writes 0600 root:voiceseek .env strictly to RAM (/run/voiceseek/app.env)
        ⚠️ ZERO plaintext secrets ever touch the EBS disk!
  ▼
3. App systemd unit starts (Hardened: ProtectSystem=strict, NoNewPrivileges=true)
     ├─ Frontend EC2: next start -p 3000  (Nginx port 80 -> 127.0.0.1:3000)
     ├─ Backend EC2:  node dist/src/main.js (PORT=4000, health /health)
     └─ Dialer EC2:   /opt/voiceseek/dialer/dialer (PORT=8080, health /health)
```

### Verified VoiceSeek Service Ports & Health Routes (From Repo)
* **Frontend (`frontend/package.json`):** `npm run start` (`next start`, port `3000`) + Next.js BFF `/api/auth/*`, `/api/calls/*`, `/api/campaigns/*`, etc.
* **Backend (`backend/src/main.ts` & `backend/package.json`):** `node dist/src/main.js` (port `4000`), global prefix `/api/v1` (excluding `webhooks/*`, `internal/*`, `health`), ALB health check `GET /health`.
* **Go Dialer (`dialer-service/Dockerfile`):** Static ARM64 Go binary `./cmd/server/main.go` (port `8080`), Internal ALB health check `GET /health`.

---

## Your Exact Action Right Now (2 Quick Checks in AWS Console)

1. **Confirm Step 5 Cleanup (`EC2 → AMIs`):**
   - Check that **`70N0Qry` (`ami-0cea334dca6c730db`)** is deregistered and **only `ami-096aab03fcd2eeab9`** (`voiceseek-prod-base-v1-1796843065`) remains.
2. **Grab Your Live ElastiCache Valkey Endpoint (`Alt+S` → `ElastiCache` → `Valkey caches`):**
   - Click **`voiceseek-prod-redis`** (it should now say **`Available`**!).
   - Copy its **Primary endpoint** (`*.use2.cache.amazonaws.com:6379` — we already have your RDS endpoint: `voiceseek-prod-db.cza4eywc87wm.us-east-2.rds.amazonaws.com:5432`).

Send a screenshot of **`voiceseek-prod-redis` details** (showing its Primary endpoint & `Available` status) — next (**Mini-Step `6.2`**) we build the production `deploy/ec2/` scripts (`systemd` units, `fetch-secrets.sh`, `nginx`, CloudWatch config), compile the ARM64 artifacts, and upload the release bundle to `s3://voiceseek-prod-deploy-artifacts-043699392309`!
