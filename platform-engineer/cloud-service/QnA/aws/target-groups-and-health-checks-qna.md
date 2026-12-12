# AWS ALB Target Groups, Health Checks & Sticky Sessions Q&A

**Provider:** AWS (`us-east-2` / Ohio)  
**Topic:** ALB Target Groups (`voiceseek-frontend-tg`, `voiceseek-backend-tg`, `voiceseek-dialer-tg`), Active Health Checks, Deregistration Delay (`30s`), and Sticky Sessions (`lb_cookie`)

---

## Q1: What is an ALB Target Group, how do Health Checks, Deregistration Delay, and Sticky Sessions work, explain all 3 Target Groups we created, how can I easily understand it, and how is it used in real-world production?

### Short Summary

A **Target Group** is the **dynamic pool of healthy EC2 instances** behind an ALB Listener rule. The ALB never sends requests directly to an Auto Scaling Group by name — instead, the **ASG automatically registers/deregisters** newly booted EC2 instances into the Target Group, and the **Target Group continuously pings each EC2's health endpoint** (`/health` or `/`). Only **`Healthy`** instances receive user traffic.

For VoiceSeek, we created 3 Target Groups matching each app tier's Nginx/Go port:
* **`voiceseek-frontend-tg`** → `HTTP:3000`, health check `/`, Stickiness **Off**
* **`voiceseek-backend-tg`** → `HTTP:4000`, health check `/health`, Stickiness **On (`lb_cookie`, `1 day`)**
* **`voiceseek-dialer-tg`** → `HTTP:8080`, health check `/health`, Stickiness **Off**

---

### Detailed Explanation

#### 1. Easy Mental Model: The Restaurant Waiter & Kitchen Roster

* **ALB** = Head Host taking orders at the front door.
* **Target Group** = The live clipboard listing which cooks are currently in the kitchen and **actually ready to cook**.
* Every 15 seconds, the Target Group calls into the kitchen: *"Hey, `/health` — are you ready?"*
  * If a cook answers `200 OK` twice in a row → marked **`Healthy`** (put on the active roster).
  * If a cook is still putting on their apron (`bootstrap-instance.sh` running) → marked **`Initial`** (no customer orders yet).
  * If a cook crashes (`502` / `503` / timeout twice in a row) → marked **`Unhealthy`** (immediately removed from customer traffic, and ASG replaces them).
  * When a shift ends (`Scale-in` or `Instance Refresh`) → marked **`Draining`** for **30 seconds (`Deregistration delay`)** so in-flight HTTP requests finish cleanly without dropping active users!

---

#### 2. How Health Checks, Deregistration Delay, and Stickiness Work

1. **Health Check Parameters (`2/2`, `5s` timeout, `15s` interval):**
   * **Path (`/` or `/health`):** Every 15 seconds, ALB nodes hit `http://<EC2_PRIVATE_IP>:<PORT><PATH>`.
   * **Healthy threshold (`2`) / Unhealthy threshold (`2`):** Takes `2 × 15s = 30s` of `200` responses for a new EC2 to start receiving traffic, and `~30s` to stop routing to a dead EC2.
   * **Notice the difference in `/health` HTTP codes in VoiceSeek:**
     * Go Dialer's `/health` returns `503` when DB/Redis is down → TG immediately marks Dialer **`Unhealthy`** if DB fails!
     * NestJS Backend's `/health` returns `200` even when `"status":"degraded"` → TG kept Backend **`Healthy`** at the Nginx/NestJS layer while we inspected `"db":"disconnected"`. *(In strict production, returning `503` when DB is down ensures broken Backend nodes never take traffic.)*
2. **Deregistration Delay (`30s` instead of AWS default `300s`):**
   * Default AWS drain time is **5 minutes (`300s`)**, which makes rolling deployments agonizingly slow. Lowering it to **`30s`** lets existing API calls finish while letting ASG rollouts finish 10× faster.
3. **Sticky Sessions (`lb_cookie` on `voiceseek-backend-tg`):**
   * Notice the `Set-Cookie: AWSALBTG=...` headers returned on `https://voiceseek.shumon.site/health`!
   * **Why Backend needs Stickiness:** Socket.IO starts with HTTP long-polling (`GET /socket.io/?EIO=4&transport=polling`) before upgrading to WebSocket (`wss://`). If polling request #1 hits Backend EC2 #1 and request #2 hits Backend EC2 #2, Socket.IO throws `Session ID unknown` (`400`)! `AWSALBTG` pins that client's session to the same Backend EC2.
   * **Why Frontend & Dialer have Stickiness OFF:** Next.js SSR and the Go Dialer are **100% stateless** (state lives in RDS & ElastiCache Valkey), so spreading requests evenly across all EC2s gives better load balancing.

---

#### 3. Explaining All 3 Target Groups We Configured

| Target Group | Protocol : Port | Attached To | Health Check Path | Deregistration Delay | Stickiness |
|---|---|---|---|---|---|
| **`voiceseek-frontend-tg`** | `HTTP:3000` | `voiceseek-prod-alb` (Default rule) | `/` (`200`) | `30s` | **Off** |
| **`voiceseek-backend-tg`** | `HTTP:4000` | `voiceseek-prod-alb` (Priority `10` `/api/v1/*`, `/webhooks/*`, `/socket.io/*`, `/health`) | `/health` (`200`) | `30s` | **On (`lb_cookie`, `1 day`)** |
| **`voiceseek-dialer-tg`** | `HTTP:8080` | `voiceseek-dialer-internal-alb` (Default) | `/health` (`200`) | `30s` | **Off** |

---

#### 4. How Target Groups Are Used in Real-World Production

* **Zero-Downtime Blue/Green & Weighted Canary Rollouts:** Production ALB rules can forward `90%` traffic to `backend-tg-v1` and `10%` to `backend-tg-v2` to safely test a new release on real traffic before shifting `100%`.
* **Graceful Shutdown Hooks (`SIGTERM`):** Apps catch `SIGTERM` from `systemd` during `Draining`, stop accepting new work, finish current DB transactions inside the `30s` deregistration window, and exit `0`.

---

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — Target Port Is Immutable After Creation:**
  * Earlier we caught `voiceseek-dialer-tg` accidentally created on port `4000` instead of `8080` — Target Group port (`3000`, `4000`, `8080`) **cannot be edited after creation**; you must recreate the TG!
  * Also: Next.js frontend didn't have an `/api/health` route, so `voiceseek-frontend-tg` uses `/` (which returns `200` SSR).
* **Gotcha 2 — Health Check Passing Requires the ALB Security Group Rule:**
  * Health checks originate from **`voiceseek-alb-sg`** (Public ALB) or **`voiceseek-internal-alb-sg`** (Internal ALB) to the EC2's Security Group (`3000`/`4000`/`8080`). Missing that SG rule causes **`Request timed out`** even when the app works on `127.0.0.1`.
