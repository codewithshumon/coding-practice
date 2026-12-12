# AWS Parameter Store Service Discovery, IMDSv2 & `tmpfs` Runtime Wiring Q&A

**Provider:** AWS (`us-east-2` / Ohio)  
**Topic:** How SSM Parameter Store (`/voiceseek/prod/dialer-url`, `/voiceseek/prod/frontend/api-url`), IMDSv2 `Role` Tags, Secrets Manager, and RAM-Only `tmpfs` (`/run/voiceseek/*.env`) Wire All 3 Tiers Together *(See [iam-kms-and-secrets-qna.md](./iam-kms-and-secrets-qna.md#q3-what-is-aws-ssm-parameter-store-how-does-it-work-explain-everything-we-configured-and-created-how-can-i-easily-understand-it-and-how-is-it-used-in-real-world-production) for Parameter Store fundamentals & pricing)*

---

## Q1: How did SSM Parameter Store, IMDSv2 `Role` tags, and RAM-only `tmpfs` secrets wire Frontend, Backend, Dialer, RDS, and ElastiCache together during Steps 6–8, and why did updating `/voiceseek/prod/dialer-url` and `/voiceseek/prod/frontend/api-url` matter so much?

### Short Summary

In Steps 6–8, **SSM Parameter Store** acted as the **dynamic service-discovery & configuration glue** across all 3 VoiceSeek tiers. Together with **IMDSv2 `Role` tags** and **`/run/voiceseek/*.env` (`tmpfs`)**, a single Golden AMI (`ami-096aab03fcd2eeab9`) boots into **Frontend**, **Backend**, or **Dialer** automatically, fetches its own tier's config/secrets into **RAM only**, and finds the Internal Dialer ALB and Public ALB URLs with **zero hardcoded IPs or secrets on disk**.

---

### Detailed Explanation

#### 1. Easy Mental Model: The Hotel Welcome Envelope in RAM

Think of every newly launched EC2 (`frontend`, `backend`, `dialer`) as a newly hired employee arriving with **identical uniform and brain** (the Golden AMI):
1. At the front door, they look at their name badge via **IMDSv2** (`tags/instance/Role`: `frontend`, `backend`, or `dialer`).
2. `bootstrap-instance.sh` downloads only their department's code (`<tier>/bundle.tar.gz`) from S3.
3. `voiceseek-secrets.service` runs `/usr/local/bin/voiceseek-fetch-secrets.sh` and hands them a **chalkboard in RAM (`/run/voiceseek/<tier>.env`)**:
   * **Secrets Manager** supplies the locked safe keys (`voiceseek/prod/db`, `jwt`, `telephony`).
   * **SSM Parameter Store** supplies the live phone directory & settings (`dialer-url`, `frontend/api-url`, `cors-origin`, `log-level`, `dialer-concurrency`).
4. When the server turns off or an EBS snapshot is taken, the RAM chalkboard vanishes — **zero plaintext DB passwords or JWT keys ever touch the hard drive**.

---

#### 2. End-to-End Traffic & Configuration Flow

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

---

#### 3. Every SSM Parameter We Used & Why Each mattered in Steps 7–8

| Parameter Name | Exact Value | Read By | Why It Was Critical in Steps 7–8 |
|---|---|---|---|
| **`/voiceseek/prod/dialer-url`** | `http://internal-voiceseek-dialer-internal-alb-612972291.us-east-2.elb.amazonaws.com:8080` | `backend` (`fetch-secrets.sh` → `DIALER_SERVICE_URL`) | Backend & Dialer no longer run on `localhost` (`docker-compose`). Adding this SSM Parameter connected Backend → Dialer through the Internal ALB with **zero Backend code changes**, confirmed by `"dialer":"connected"` in `/health`! |
| **`/voiceseek/prod/frontend/api-url`** | Updated from `https://api.voiceseek.shumon.site` → **`https://voiceseek.shumon.site`** (`Version 2`) | `frontend` (`fetch-secrets.sh` → `NESTJS_API_URL`) | We chose **single-domain ALB path routing** (`https://voiceseek.shumon.site/api/v1/*`) instead of a separate `api.` subdomain. Catching and updating this Parameter prevented broken Next.js server-side proxy calls! |
| **`/voiceseek/prod/cors-origin`** | `https://voiceseek.shumon.site` | `backend` (`CORS_ORIGIN`) | Matches the live frontend origin so authenticated browser requests pass CORS. |
| **`/voiceseek/prod/log-level`** | `info` | `backend` & `dialer` (`LOG_LEVEL`) | Lets you bump logs to `debug` without rebuilding code or Golden AMI. |
| **`/voiceseek/prod/dialer-concurrency`** | `50` | `dialer` (`MAX_CONCURRENCY`) | Lets you tune outbound call concurrency via SSM + service restart (`$0.00`). |

---

#### 4. How Parameter Store + Secrets Are Used in Real-World Production

1. **Dynamic Config Without Rebuilding Artifacts:**
   * Changing an upstream URL, feature flag, or concurrency limit happens in SSM Parameter Store (`$0.00` Standard tier) followed by an ASG `Instance Refresh` — CI/CD doesn't have to recompile code.
2. **Least-Privilege IAM Path Scoping:**
   * `voiceseek-frontend-ec2-role` can **only** read `/voiceseek/prod/frontend/*` (zero access to RDS DB passwords or Twilio keys in Secrets Manager!).
   * `voiceseek-backend-ec2-role` & `voiceseek-dialer-ec2-role` can only read their exact required secrets/parameters.
3. **Never Bake Secrets Into AMIs or S3 Bundles:**
   * S3 release bundles (`bundle.tar.gz`) contain **only compiled code + unit files** — zero `.env` secrets. Every runtime secret is fetched live at boot into `/run/voiceseek/*.env` (`tmpfs`).

---

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — Parameter Store Changes Don't Auto-Reload Already Running Processes:**
  * Editing `/voiceseek/prod/frontend/api-url` updates SSM immediately, **but** already-running EC2s only read SSM when `voiceseek-secrets.service` runs! Always either reboot/refresh the ASG (`Instance Refresh`) or run `systemctl restart voiceseek-secrets voiceseek-<tier>` via SSM.
* **Gotcha 2 — Secrets Manager JSON Over Hardcoded Endpoints:**
  * Hardcoding `RDS_HOST` in `fetch-secrets.sh` caused a 1-letter typo (`cza4oywc87wm` vs `cza4eywc87wm`). Reading `.host`, `.port`, `.dbname` directly from Secrets Manager `voiceseek/prod/db` makes AWS Secrets Manager the single source of truth!
