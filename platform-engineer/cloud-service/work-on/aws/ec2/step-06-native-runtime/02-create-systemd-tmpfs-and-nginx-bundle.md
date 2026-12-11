# Step 6 — Mini-Step 6.2: `systemd`, `tmpfs` Secrets, Nginx & CloudWatch Runtime Bundle

## Goal
Create VoiceSeek's complete **No-Docker production EC2 runtime suite** under `/mnt/D/acoscale-company/voiceseek/deploy/ec2/` and verify every security, port, and secret-mapping detail before packaging and uploading to S3.

---

## Files Created in `voiceseek/deploy/ec2/`

| File | Purpose | Key Production Design Decisions |
|---|---|---|
| `scripts/fetch-secrets.sh` | Hydrates `/run/voiceseek/<tier>.env` on boot | Uses **IMDSv2** (`X-aws-ec2-metadata-token`) to read the `Role` instance tag (`frontend` \| `backend` \| `dialer`). Writes `0640 root:voiceseek` directly to **RAM-only `tmpfs`**. Maps `JWT_SECRET` → `JWT_ACCESS_SECRET` (matching `jwt.config.ts`), `TELNYX_WEBHOOK_PUBLIC_KEY` → `TELNYX_PUBLIC_KEY` (matching `telephony.config.ts`), URL-encodes DB password via `jq '@uri'`, and sets `REDIS_URL=rediss://master.voiceseek-prod-redis.x4dexy.use2.cache.amazonaws.com:6379`. |
| `systemd/voiceseek-secrets.service` | `Type=oneshot` pre-boot unit | Runs `/usr/local/bin/voiceseek-fetch-secrets.sh` `Before=` all app units so `/run/voiceseek/*.env` exists in RAM before Node.js or Go starts. |
| `systemd/voiceseek-frontend.service` | Next.js runtime unit | Hardened (`NoNewPrivileges=true`, `ProtectSystem=strict`, `PrivateTmp=true`, `ProtectHome=true`, `User=voiceseek`). Binds `127.0.0.1:3001` behind Nginx on `:3000`. |
| `systemd/voiceseek-backend.service` | NestJS API runtime unit | Same `systemd` hardening; binds `127.0.0.1:4001` behind Nginx on `:4000`. |
| `systemd/voiceseek-dialer.service` | Go Power Dialer unit | Runs compiled ARM64 static binary `/opt/voiceseek/dialer/dialer` on `:8080`. |
| `nginx/voiceseek-frontend.conf` | Frontend reverse proxy (`:3000` → `:3001`) | Listens on **`3000`** (matching `voiceseek-frontend-sg`), serves immutable `/_next/static/` cache headers, gzip, and buffers slow clients away from Node's event loop. |
| `nginx/voiceseek-backend.conf` | Backend reverse proxy (`:4000` → `:4001`) | Listens on **`4000`** (matching `voiceseek-backend-sg`), preserves WebSocket `Upgrade`/`Connection` for **`/socket.io/`**, and routes `/health` cleanly for ALB checks. |
| `cloudwatch/amazon-cloudwatch-agent.json` | Unified telemetry config | Streams `/var/log/voiceseek/*.log` + `/var/log/nginx/error.log` + memory/disk metrics to CloudWatch over VPC Interface Endpoints (`logs` & `monitoring`). |
| `scripts/bootstrap-instance.sh` | Launch Template User-Data installer | Pulls `<tier>/bundle.tar.gz` from S3 (matching Step 3 IAM policies), installs configs/units, ensures native ARM64 `node_modules`, and starts `systemd`. |
| `scripts/package-ec2-bundle.sh` | Reference build & tarball script | Cross-compiles Go Dialer (`linux/arm64`), runs `nest build` & `next build` via `pnpm` (baking `https://voiceseek.shumon.site` + `wss://voiceseek.shumon.site`), and packages `frontend`, `backend`, and `dialer`. |

---

## Crucial Real-World Catch Caught Before Building
* **1. Least-Privilege S3 Prefix Matching:** Your Step 3 IAM roles scope S3 reads strictly to `voiceseek-prod-deploy-artifacts-043699392309/frontend/*`, `backend/*`, and `dialer/*` — so **AWS CodeBuild** uploads `bundle.tar.gz` + `bootstrap-instance.sh` into each tier's own prefix!
* **2. Native C++ Addons (`bcrypt` + `Prisma` + Next.js SWC):** Running **AWS CodeBuild (`ARM64` / `aarch64`)** installs pure ARM64 `node_modules` natively (`t4g`-compatible), and `bootstrap-instance.sh` also auto-recovers via `pnpm install --prod --frozen-lockfile` if `node_modules` is omitted.

---

## Immediate Next Step (`Mini-Step 6.3`)
Set up **AWS CodeConnections (`voiceseek-github-conn`) → `buildspec.yml` → AWS CodeBuild (ARM64) → AWS CodePipeline (`voiceseek-prod-pipeline`)** so AWS automatically builds and uploads `<tier>/bundle.tar.gz` to **`s3://voiceseek-prod-deploy-artifacts-043699392309`**!

