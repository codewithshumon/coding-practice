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
| `scripts/bootstrap-instance.sh` | Launch Template User-Data installer | Pulls `<tier>.tar.gz` from S3, installs configs/units, ensures native ARM64 `node_modules` (`bcrypt` & `@prisma/client` cannot cross-run x86→ARM64!), and starts `systemd`. |
| `scripts/package-ec2-bundle.sh` | Local build & tarball packager | Cross-compiles Go Dialer for `linux/arm64`, runs `nest build` & `next build` (baking `https://voiceseek.shumon.site` + `wss://voiceseek.shumon.site`), and produces `frontend.tar.gz`, `backend.tar.gz`, and `dialer.tar.gz`. |

---

## Crucial Real-World Catch Caught Before Building
* **Native C++ Addons (`bcrypt` + `Prisma` + Next.js SWC):** Because our EC2 instances run on **ARM64 Graviton (`t4g.micro`, `ami-096aab03fcd2eeab9`)** while a developer laptop is typically **x86_64**, copying `node_modules` compiled on x86_64 causes `Exec format error` on `bcrypt.node`.
* **Clean Solution:** `package-ec2-bundle.sh` packages compiled JS (`dist/`, `.next/`) + `package-lock.json` cleanly, and `bootstrap-instance.sh` installs pure `arm64` production `node_modules` natively on first boot (until Step 8 CI/CD builds directly on `ubuntu-24.04-arm`!).

---

## Immediate Next Step (`Mini-Step 6.3`)
Run `deploy/ec2/scripts/package-ec2-bundle.sh` locally to compile & package `frontend.tar.gz`, `backend.tar.gz`, and `dialer.tar.gz`, then upload the release bundle to **`s3://voiceseek-prod-deploy-artifacts-043699392309/releases/current/`**!
