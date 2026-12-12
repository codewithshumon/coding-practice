# AWS DNS Cutover & Real-World Production Troubleshooting Q&A

**Provider:** AWS (`us-east-2` / Ohio) + Namecheap DNS  
**Topic:** DNS CNAME Cutover (`voiceseek.shumon.site` → `voiceseek-prod-alb`) and the 5 Real Production Failures Debugged & Solved Live in Steps 7–8

---

## Q1: How does DNS routing (`CNAME` vs `ALIAS` + ACM validation) work with an AWS ALB, and what real-world production issues did we debug and fix live in Steps 7–8?

### Short Summary

In **Step 8**, `voiceseek.shumon.site` initially returned `DNS_PROBE_FINISHED_NXDOMAIN` because Namecheap (`dns1.registrar-servers.com`) still pointed the `voiceseek` CNAME at your **old deleted Fargate ALB** (`voiceseek-prod-alb-1014916095.us-east-2.elb.amazonaws.com`). Updating the CNAME to your new EC2 ALB (`voiceseek-prod-alb-19195851.us-east-2.elb.amazonaws.com`) immediately brought **`https://voiceseek.shumon.site`** and **`/health`** live with **`HTTP/2 200`**.

Along the way in Steps 7–8, we also diagnosed and fixed **5 real-world production infrastructure bugs** across KMS, RDS TLS, bash env parsing, and Prisma schema sync.

---

### Detailed Explanation

#### 1. How Namecheap DNS + ACM Certificate + ALB Work Together

Look at the 3 DNS records in Namecheap (`shumon.site → Advanced DNS`):

| Record Type | Host | Value | Purpose |
|---|---|---|---|
| **`CNAME Record`** | `voiceseek` | `voiceseek-prod-alb-19195851.us-east-2.elb.amazonaws.com` | Points `https://voiceseek.shumon.site` at your active Public ALB (`3.129.186.13`, `52.14.247.32`, `3.149.72.184`). |
| **`CNAME Record`** | `_04431f5d025a...` | `_6c335f5b1d1aff9e6e3aa6e464571556.wzccmgtwzk.ac...` | **ACM DNS Validation Record.** Never delete this — AWS checks it automatically to auto-renew your `*.shumon.site` HTTPS certificate forever (`$0.00`). |
| **`ALIAS Record`** | `@` | *(Previously old ALB `1014916095`)* | Used only for the apex root domain (`shumon.site` without `www`/`voiceseek`), because standard DNS forbids `CNAME` on `@`. |

**Why `CNAME` (Not an `A` Record With IP Address)?**
* ALB IP addresses change automatically as AWS scales or replaces ALB nodes. A `CNAME` follows the ALB's DNS hostname automatically so your site never goes down when AWS swaps ALB IPs.

---

#### 2. The 5 Real Production Failures We Diagnosed & Solved Live

| # | Exact Symptom We Saw | Root Cause | Permanent Fix & Lesson Learned |
|---|---|---|---|
| **1** | **Dialer ASG stayed at `0` instances:** `Client.InvalidKMSKey.InvalidState` | Golden AMI EBS volume is encrypted with `voiceseek-prod-kms`, and **`AWSServiceRoleForAutoScaling`** wasn't listed under KMS Key Users. | Added `AWSServiceRoleForAutoScaling` to `voiceseek-prod-kms` → **Key policy → Key users**. **Rule:** Any CMK-encrypted AMI launched by an ASG requires `AWSServiceRoleForAutoScaling` KMS permission! |
| **2** | **Dialer `/health` returned `503`:** `"db":"disconnected"`, `no such host` | `fetch-secrets.sh` had a 1-letter RDS hostname typo (`cza4oywc87wm` instead of `cza4eywc87wm`). | Updated `fetch-secrets.sh` to **read `.host`, `.port`, `.dbname` dynamically from Secrets Manager (`voiceseek/prod/db`)** with `cza4eywc87wm` only as fallback. |
| **3** | **Backend `/health` returned `"db":"disconnected"` (`TlsConnectionError: self-signed certificate in certificate chain`)** *(while Dialer Go worked!)* | Node `pg` v8.21 (`@prisma/adapter-pg` v7.8.0) treats `?sslmode=require` (without `uselibpqcompat=true`) as strict CA validation and **overrides** `{ ssl: { rejectUnauthorized: false } }`, while Ubuntu lacked AWS's RDS Root CA. Go `pgx` only checks encryption for `sslmode=require`. | Downloaded AWS's official **`https://truststore.pki.rds.amazonaws.com/global/global-bundle.pem`** to `/etc/ssl/certs/aws-rds-global-bundle.pem`, added `sslrootcert=...` + `NODE_EXTRA_CA_CERTS=...` (`fetch-secrets.sh` commit `0bc9f48`). **Real verified TLS!** |
| **4** | **`prisma migrate deploy` tried `localhost:5434` despite `source /run/voiceseek/backend.env`:** | Unquoted `DATABASE_URL=postgresql://...?sslmode=require&connection_limit=10`! `systemd EnvironmentFile=` treats `&` literally, **but `bash source` treats unquoted `&` as "run assignment in background"**, leaving `DATABASE_URL` empty in the shell! | Quoted `DATABASE_URL="..."` in `fetch-secrets.sh` (`0bc9f48`) so both `systemd` and `bash source` parse `&` cleanly. |
| **5** | **`prisma migrate deploy` said `No migration found` + `voiceseek.shumon.site` gave `NXDOMAIN`:** | (a) `backend/prisma/migrations/20260617...` was never committed to Git (only `schema.prisma` was tracked).<br>(b) Namecheap CNAME pointed to old deleted Fargate ALB (`1014916095`) instead of new EC2 ALB (`19195851`). | (a) Ran `./node_modules/.bin/prisma db push` in SSM to create all tables in RDS from `schema.prisma` (`634ms`).<br>(b) Updated Namecheap CNAME to `voiceseek-prod-alb-19195851.us-east-2.elb.amazonaws.com` → **`HTTP/2 200` live!** |

---

#### 3. How Senior Engineers Debug Production Incidents (The Playbook We Used)

1. **Test Inside-Out (Don't Guess From the Browser First):**
   * Browser `502` or `NXDOMAIN` hides the real error. We checked:
     1) **DNS layer:** `dig voiceseek.shumon.site @dns1.registrar-servers.com` & `@1.1.1.1`
     2) **Instance loopback:** `curl -i http://127.0.0.1:8080/health` & `:4000/health` via **SSM Session Manager**
     3) **App logs + runtime env:** `/var/log/voiceseek/*.log`, `/var/log/cloud-init-output.log`, `/run/voiceseek/*.env`
2. **Temporarily Freeze ASG Termination When Debugging Boot Failures:**
   * Suspending `HealthCheck` + `ReplaceUnhealthy` on `voiceseek-dialer-asg` kept `i-08896ee9a578d4e42` alive long enough to inspect logs via SSM — then re-enabling them restored full self-healing.
3. **Never Patch Only on the Live Server ("No Pet Servers"):**
   * Every fix we verified in SSM (`cza4eywc87wm`, RDS CA bundle, quoted `DATABASE_URL`) was immediately saved into Git (`deploy/ec2/scripts/fetch-secrets.sh`) and rebuilt via **CodePipeline** so future auto-scaled EC2s boot cleanly from day 1.

---

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — Browser Negative DNS Caching:**
  * Even after updating Namecheap CNAME and seeing `1.1.1.1` resolve immediately, Chrome can cache `NXDOMAIN` locally for a few minutes (use **Incognito** or `curl --resolve` to confirm right away).
* **Gotcha 2 — Prisma Connection Parameters Break `psql`:**
  * Prisma URLs include `?connection_limit=10`, which `psql` (`libpq`) rejects as `invalid URI query parameter`. Always strip Prisma-only query params before passing a `DATABASE_URL` to `psql`.
