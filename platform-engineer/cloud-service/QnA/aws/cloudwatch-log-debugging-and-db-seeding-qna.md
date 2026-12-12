# CloudWatch Log Auto-Creation, Timestamps & RDS Database Seeding Q&A

**Provider:** AWS (`us-east-2` / Ohio) + VoiceSeek NestJS/Prisma  
**Topic:** How CloudWatch Log Groups Auto-Create, Why Login Hit `backend` Instead of `frontend`, `UTC (Z)` vs Local Timestamps, and `prisma db push` vs `prisma/seed.ts`

---

## Q1: How do CloudWatch Log Groups auto-create with retention policies (`CloudWatchAgentServerPolicy` vs CodeBuild/RDS defaults), why did `POST /api/v1/auth/login` appear in `backend` logs (`UTC Z`) instead of `frontend`, and why did login return `Invalid email or password` on an empty `prisma db push` database until `prisma/seed.ts` runs?

### Short Summary

We never clicked **Create log group** manually — AWS services and the **CloudWatch Agent** auto-created all **7 Log Groups** on first log write:
* The **4 `/voiceseek/prod/ec2/*` groups** were auto-created by CloudWatch Agent from [amazon-cloudwatch-agent.json](/mnt/D/acoscale-company/voiceseek/deploy/ec2/cloudwatch/amazon-cloudwatch-agent.json) with **`2 weeks` (`14 days`)** retention using `CloudWatchAgentServerPolicy`.
* The other **3 groups** (`/aws/codebuild/...`, `/aws/rds/...`, `RDSOSMetrics`) were auto-created by **CodeBuild** and **RDS** (`Never expire` / `1 month` defaults).

When you tested login at `https://voiceseek.shumon.site/login`, ALB path routing sent `POST /api/v1/auth/login` straight to **Backend**, which logged `401 Invalid email or password` in **UTC (`Z`)** because `prisma db push` created empty tables without running [seed.ts](/mnt/D/acoscale-company/voiceseek/backend/prisma/seed.ts).

---

### Detailed Explanation

#### 1. Easy Mental Model: Auto-Created Filing Cabinets & UTC Clocks

* **CloudWatch Log Groups = Self-Labeling Filing Cabinets:**
  * Instead of creating folders manually beforehand, our config tells the CloudWatch Agent: *"Deliver `/var/log/voiceseek/backend.log` to drawer `/voiceseek/prod/ec2/backend` and shred pages older than `14` days."*
  * On first delivery, the Agent asks AWS CloudWatch (using `CloudWatchAgentServerPolicy` over the **`logs` PrivateLink endpoint**): *"Create this drawer if missing, set `2 weeks` retention, and file this page."*
* **Why All Logs Use UTC (`2026-12-12T21:04:50.078Z`):**
  * Cloud servers run in **UTC (`UTC+0`)** worldwide so servers in Ohio (`us-east-2`), Ireland, and engineers in Bangladesh (`UTC+6`) or the US can correlate incidents without timezone confusion.
  * `21:04:50Z` (`Z` = Zulu/UTC) + `6 hours` = **`03:04:50 AM` Bangladesh time (Dec 13)**. In the CloudWatch Console, switching the **`UTC timezone ▾`** dropdown to **`Local timezone`** converts timestamps automatically in the browser!

---

#### 2. How Each of the 7 CloudWatch Log Groups Was Created

| Log Group | Created By | Retention | What's Inside |
|---|---|---|---|
| **`/voiceseek/prod/ec2/frontend`** | CloudWatch Agent (`amazon-cloudwatch-agent.json`) | **`2 weeks`** | Next.js startup (`▲ Next.js 16.2.9`, `Ready in 2.3s`) & SSR errors |
| **`/voiceseek/prod/ec2/backend`** | CloudWatch Agent (`amazon-cloudwatch-agent.json`) | **`2 weeks`** | NestJS HTTP logs (`POST /api/v1/auth/login → 401`, `/health`, Prisma errors) |
| **`/voiceseek/prod/ec2/dialer`** | CloudWatch Agent (`amazon-cloudwatch-agent.json`) | **`2 weeks`** | Go Power Dialer zap JSON logs (`dialer` HTTP & DB/Redis status) |
| **`/voiceseek/prod/ec2/nginx-error`** | CloudWatch Agent (`amazon-cloudwatch-agent.json`) | **`2 weeks`** | Nginx upstream `502`/`504` errors if Node stops listening on `:3001`/`:4001` |
| **`/aws/codebuild/voiceseek-prod-build`** *(+ `-deploy`)* | AWS CodeBuild (`voiceseek-codebuild-role`) | `Never expire` | ARM64 build & Stage 3 deploy logs |
| **`/aws/rds/instance/voiceseek-prod-db/postgresql`** | Amazon RDS (`voiceseek-prod-db`) | `Never expire` | PostgreSQL database engine logs |
| **`RDSOSMetrics`** | Amazon RDS Enhanced Monitoring | `1 month` | RDS host OS CPU/memory metrics |

---

#### 3. Why `POST /api/v1/auth/login` Appeared in `backend` (Not `frontend`) & Why It Returned `401`

1. **ALB Splits Browser Page Load vs. API Call:**
   * Opening `https://voiceseek.shumon.site/login` loads HTML/JS from **`voiceseek-frontend-tg`** (`frontend` EC2).
   * Clicking **Sign In** sends `POST /api/v1/auth/login`, which matches ALB Listener Rule **Priority `10`** (`/api/v1/*`) → routed straight to **`voiceseek-backend-tg`** (`backend` EC2), never touching `frontend`!
2. **Why `401 Invalid email or password` Proved Everything Worked:**
   * Earlier we ran `./node_modules/.bin/prisma db push` to create empty tables (`users`, `plans`, `phone_numbers`) in `voiceseek-prod-db`, **not** `seed.ts`.
   * So when you submitted `shumon@acoscale.com`, Backend queried RDS `users`, found `0` matching rows, and cleanly returned `401 Invalid email or password` (`64ms`)!
   * Running `npx -y tsx prisma/seed.ts` (since `ts-node` is a `devDependency` omitted by `pnpm install --prod`) populates the `Free`/`Pro`/`Business` plans, `shumon@acoscale.com` (`Password123!`), `admin@voiceseek.com`, and the Dallas number `+14696388176`.

---

#### 4. How Logs & Seeding Are Managed in Real-World Production

1. **Pre-Create Log Groups in IaC (Terraform) With Retention:**
   * While Agents auto-create log groups nicely, **AWS services like CodeBuild & RDS default to `Never expire`** — quietly accumulating indefinite storage costs! Production teams explicitly manage log groups in Terraform with `retention_in_days = 14` (or `30`/`90`).
2. **Never Auto-Run `seed.ts` on App Boot:**
   * Seeding is an **idempotent one-off job** (`upsert`), never run on every ASG scale-out or reboot — otherwise horizontal EC2 scaling could overwrite edited user passwords (`seed.ts` resets `passwordHash` in `update: { passwordHash }`)!
3. **Structured JSON Logs Without ANSI Color Codes:**
   * Notice `[32m` `[39m` escape codes in NestJS logs (`[32mLOG[39m`) — terminal color codes make CloudWatch Logs Insights filtering harder. Production NestJS services emit plain JSON logs (`NO_COLOR=true` or Pino/Winston JSON logger).

---

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — CloudWatch `Log Analytics` Requires Clicking `Run`:**
  * Opening `Log Analytics` shows an empty screen until you click **`Run (Ctrl+Enter)`**; for fast debugging of one instance, **Log streams → `Start tailing`** is simpler and instant.
* **Gotcha 2 — Check `Local timezone` vs `UTC timezone` Before Thinking Logs Are Missing:**
  * Looking for `3:04 AM` logs in a `UTC timezone` view (`21:04` the previous UTC date!) makes engineers think logs disappeared during night-time debugging!
