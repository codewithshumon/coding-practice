# Mini-Step 7.1a: Create Frontend ALB Target Group (`voiceseek-frontend-tg`) (`$0.00` FREE)

**Step:** Step 7 — Target Groups, ALBs, Launch Templates & Tiered ASGs (`step-07-alb-launch-templates-asg`)  
**Mini-Step:** `7.1a`  
**Previous:** Step 6 (`6.4` — Verified `backend/`, `dialer/`, `frontend/` bundles in `s3://voiceseek-prod-deploy-artifacts-043699392309`)  
**Next:** `02-create-backend-target-group.md` (`voiceseek-backend-tg` on `:4000` with Stickiness + `30s` Draining)

---

## Step 7 Cost Preview Before We Start

- **Free (`$0.00`):** All **3 Target Groups** (`7.1`) and all **3 Launch Templates** (`7.4`) cost **`$0.00`**. We build these `$0.00` foundations first!
- **Metered when created later (`7.2`+):** Each ALB (`voiceseek-dialer-internal-alb` & `voiceseek-prod-alb`) costs ~$0.0225/hr (~$16/mo) + LCU unless within AWS Free Tier (`750 ALB hrs/mo`), and EC2 instances (`t4g.micro`) use Free Tier (`750 hrs/mo` Linux) or ~$0.0084/hr (~$0.20/day).

---

## Where to Go in the AWS Console

1. Press **`Alt+S`** → type **`Target Groups`** → click **Target Groups** *(under EC2 → Load Balancing)*.
2. **Region Check:** Confirm **`US East (Ohio) us-east-2`** in the top-right header.
3. Click the orange **`Create target group`** button.

---

## Quick Reference Table (`Step 1: Specify group details`)

| # | Exact Console Field Name | Value to Put | Cost Impact | Mutability |
|---|---|---|---|---|
| 1 | **Choose a target type** | **`Instances`** | `$0.00` | **Immutable** |
| 2 | **Target group name** | `voiceseek-frontend-tg` | `$0.00` | **Immutable** |
| 3 | **Protocol : Port** | **`HTTP`** : **`3000`** *(matches Nginx in `voiceseek-frontend.conf` & `voiceseek-frontend-sg`!)* | `$0.00` | **Immutable** |
| 4 | **IP address type** | **`IPv4`** | `$0.00` | **Immutable** |
| 5 | **VPC** | **`vpc-0fcfda76ad0940eec`** (`voiceseek-prod-vpc`) | `$0.00` | **Immutable** |
| 6 | **Protocol version** | **`HTTP1`** | `$0.00` | **Immutable** |
| 7 | **Health check protocol** | **`HTTP`** | `$0.00` | Mutable anytime |
| 8 | **Health check path** | **`/`** *(Note: Next.js serves `/` HTTP `200`; there is no `/api/health` route!)* | `$0.00` | Mutable anytime |
| 9 | **Advanced health check → Health check port** | **`Traffic port`** (`3000`) | `$0.00` | Mutable anytime |
| 10 | **Advanced health check → Healthy threshold** | **`2`** | `$0.00` | Mutable anytime |
| 11 | **Advanced health check → Unhealthy threshold** | **`2`** | `$0.00` | Mutable anytime |
| 12 | **Advanced health check → Timeout** | **`5`** seconds | `$0.00` | Mutable anytime |
| 13 | **Advanced health check → Interval** | **`15`** seconds | `$0.00` | Mutable anytime |
| 14 | **Advanced health check → Success codes** | **`200`** | `$0.00` | Mutable anytime |
| 15 | **Tags** | `Name=voiceseek-frontend-tg`, `Environment=prod`, `Project=voiceseek`, `Tier=frontend` | `$0.00` | Mutable anytime |

> **Step 2 (`Register targets`):** Do **NOT** register any targets manually — our **Auto Scaling Group (`voiceseek-frontend-asg`)** registers instances automatically as they boot! Just click **`Create target group`**.

---

## Verification & Immediate Next Step
1. Fill **Step 1**, click **`Next`**, leave **Register targets** empty, and click **`Create target group`**.
2. Send a screenshot of **`voiceseek-frontend-tg`** created (`$0.00` FREE) — next (`7.1b`) we create **`voiceseek-backend-tg`**!
