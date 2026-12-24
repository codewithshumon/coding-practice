# Amazon EKS Prisma Schema Sync (`db push`), Namecheap DNS Cutover & ALB HTTPS Testing (`curl --resolve`) Q&A

**Services:** Amazon EKS (`v1.37`), Amazon RDS (`PostgreSQL 16`), Prisma (`v7`), Application Load Balancer (`ALB`), AWS ACM (`*.shumon.site`), Namecheap DNS  
**Topic:** Part-by-Part Breakdown of `./node_modules/.bin/prisma db push` (vs `migrate deploy` & `pnpm`), Updating the `CNAME` Record to the EKS Shared ALB, and Testing Real HTTPS + ACM TLS Certificates *Before* DNS Propagates Using `dig +short` + `curl --resolve`

---

## Q1: Why did we run `./node_modules/.bin/prisma db push` instead of `pnpm prisma migrate deploy`?

### Short Summary

1. **`./node_modules/.bin/prisma`** invokes the already-installed Prisma CLI **directly**, skipping `pnpm` / Corepack's automatic network download and dependency check (which failed with `Permission denied` because the container runs safely as non-root `USER node`).
2. **`db push`** syncs the exact current `prisma/schema.prisma` directly to RDS PostgreSQL in milliseconds when `prisma/migrations` is empty or missing from the container image — whereas **`migrate deploy`** only applies versioned SQL files inside `prisma/migrations/`.

---

### Detailed Explanation

#### 1. `pnpm prisma` vs. `./node_modules/.bin/prisma`

| Command | What Happens Inside Non-Root Container (`USER node`) |
|---|---|
| **`pnpm prisma ...`** | Corepack downloads `pnpm` over the internet, then `pnpm` tries to rewrite `/app/node_modules/.pnpm-workspace-state-v1.json` → **warns / fails `EACCES: Permission denied`**. |
| **`./node_modules/.bin/prisma ...`** | Executes the local binary straight out of `/app/node_modules` — **zero internet download, zero writes, zero warnings, finishes in ~300ms!** |

#### 2. `prisma db push` vs. `prisma migrate deploy`

| Command | Reads From | Best Used When | Safe for Real Production? |
|---|---|---|---|
| **`prisma db push`** | `prisma/schema.prisma` directly | Fresh lab/staging DBs or when no `migrations/` folder exists | Careful — no SQL migration history; can prompt/drop on destructive changes |
| **`prisma migrate deploy`** | `prisma/migrations/*.sql` | **Production CI/CD** with versioned, reviewed SQL history | **Yes (Best Practice!)** |

### Common Gotchas & Interview Takeaways

* **Always verify `prisma/migrations/` is copied into your Docker image** (and not excluded by `.dockerignore` or stale compared to `schema.prisma`) before relying on `migrate deploy` in production CI/CD.
* **Best production pattern:** Run database migrations as a **dedicated Kubernetes `Job`** (or CI/CD pre-deploy step) *before* rolling out the new app Pods — rather than running migrations automatically inside every Pod replica's startup command (which causes race conditions when scaling to 2+ replicas!).

---

## Q2: Why do we point Namecheap's `CNAME` to the ALB's DNS name (`k8s-voiceseekshared-...elb.amazonaws.com`) instead of an IP address?

### Short Summary

AWS Application Load Balancers are **elastic and managed**: AWS periodically replaces their underlying nodes and **rotates their public IP addresses** automatically during scaling, AZ failover, or patching. A **`CNAME` record** points `voiceseek.shumon.site` to the ALB's **stable DNS name**, so AWS transparently handles IP changes with zero downtime.

---

### Detailed Explanation

* **Namecheap `CNAME`:**
  * Host: `voiceseek`
  * Value: `k8s-voiceseekshared-a3df580773-141561118.us-east-2.elb.amazonaws.com`
  * TTL: `1 min` (low TTL makes DNS cutovers and rollbacks fast!).
* **Why Route 53 `Alias` beats `CNAME` on root domains (`shumon.site`):** Standard DNS forbids a `CNAME` on a bare/apex domain (`shumon.site`), though subdomains like `voiceseek.shumon.site` work cleanly with `CNAME` on any DNS provider (Namecheap, Cloudflare, Route 53).

---

## Q3: What do `ALB_IP=$(dig +short ...)`, `curl --resolve ... /health`, and `curl -sSI ... /` do part by part?

### Short Summary

They let you test **real end-to-end HTTPS** — including **Host-based Ingress routing**, **ALB TLS listener (`443`)**, **AWS ACM wildcard certificate verification (`*.shumon.site`)**, and **Pod responses** — **immediately**, without waiting for public DNS propagation!

---

### Detailed Explanation

```bash
ALB_IP=$(dig +short k8s-voiceseekshared-a3df580773-141561118.us-east-2.elb.amazonaws.com | head -n1)
curl -sS --resolve "voiceseek.shumon.site:443:${ALB_IP}" https://voiceseek.shumon.site/health; echo
curl -sSI --resolve "voiceseek.shumon.site:443:${ALB_IP}" https://voiceseek.shumon.site/ | head -n 10
```

| Part / Flag | Exact Meaning | Why It Matters |
|---|---|---|
| **`dig +short <alb-dns> \| head -n1`** | Looks up the ALB's current public IP addresses (`+short` prints IPs only) and takes the first one. | Gives `curl` a real IP to connect to right now. *(Note: `k8s-...elb.amazonaws.com` returns 2–3 IPs, one per public AZ!)* |
| **`--resolve "voiceseek.shumon.site:443:${ALB_IP}"`** | Tells `curl` internally: *"For `voiceseek.shumon.site` on port `443`, connect to `${ALB_IP}` instead of querying DNS."* | **Much better than `curl https://<ip>`!** Because `curl` still sends the real **TLS SNI (`voiceseek.shumon.site`)** and **`Host: voiceseek.shumon.site`** header — so both **ACM TLS cert verification** AND **Ingress host routing** work identically to a real browser! |
| **`-sS`** | **`-s`** silent (hides progress meter), **`-S`** still prints errors if TLS/connection fails. | Clean JSON output without hiding real errors. |
| **`-I`** | Sends an HTTP **`HEAD`** request and prints **response headers only** (no big HTML body). | Quickly verifies `HTTP/2 200` (or `307`/`308` redirect) on the Next.js frontend. |
| **`\| head -n 10`** | Shows just the status line and top headers. | Keeps output concise and easy to scan. |

### Common Gotchas & Interview Takeaways

* **Why `curl -H "Host: voiceseek.shumon.site" https://$ALB_IP` fails:** With raw IP in the URL, TLS checks the certificate against the IP instead of `*.shumon.site` and fails with SSL mismatch! Always use **`--resolve`** when testing HTTPS virtual hosts before DNS cutover.
* **Testing HTTP → HTTPS redirect too:** Swap `443` for `80` and `https://` for `http://` with `-I` — you should see **`301 Moved Permanently`** redirecting to `https://voiceseek.shumon.site:443/` (proving `alb.ingress.kubernetes.io/ssl-redirect: "443"` is active!).
