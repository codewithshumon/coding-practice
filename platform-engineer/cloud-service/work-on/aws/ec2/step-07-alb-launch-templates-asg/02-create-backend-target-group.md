# Mini-Step 7.1b: Create Backend ALB Target Group (`voiceseek-backend-tg`) (`$0.00` FREE)

**Step:** Step 7 — Target Groups, ALBs, Launch Templates & Tiered ASGs (`step-07-alb-launch-templates-asg`)  
**Mini-Step:** `7.1b`  
**Previous:** [01-create-frontend-target-group.md](./01-create-frontend-target-group.md) (`voiceseek-frontend-tg` on `:3000`)  
**Next:** `03-create-dialer-target-group.md` (`voiceseek-dialer-tg` on `:8080`)

---

## Quick Reference Table (`Step 1: Specify group details`)

| # | Exact Console Field Name | Value to Put | Cost Impact | Mutability |
|---|---|---|---|---|
| 1 | **Choose a target type** | **`Instances`** | `$0.00` | **Immutable** |
| 2 | **Target group name** | `voiceseek-backend-tg` | `$0.00` | **Immutable** |
| 3 | **Protocol : Port** | **`HTTP`** : **`4000`** *(matches Nginx in `voiceseek-backend.conf` & `voiceseek-backend-sg`!)* | `$0.00` | **Immutable** |
| 4 | **IP address type** | **`IPv4`** | `$0.00` | **Immutable** |
| 5 | **VPC** | **`vpc-0fcfda76ad0940eec`** (`voiceseek-prod-vpc`) | `$0.00` | **Immutable** |
| 6 | **Protocol version** | **`HTTP1`** *(required for ALB WebSocket `/socket.io/` Upgrade!)* | `$0.00` | **Immutable** |
| 7 | **Health check protocol** | **`HTTP`** | `$0.00` | Mutable anytime |
| 8 | **Health check path** | **`/health`** *(matches `HealthController` + Nginx `location = /health`!)* | `$0.00` | Mutable anytime |
| 9 | **Advanced health check → Health check port** | **`Traffic port`** (`4000`) | `$0.00` | Mutable anytime |
| 10 | **Healthy / Unhealthy threshold** | **`2`** / **`2`** | `$0.00` | Mutable anytime |
| 11 | **Timeout / Interval / Success codes** | **`5`** s / **`15`** s / **`200`** | `$0.00` | Mutable anytime |
| 12 | **Tags** | `Name=voiceseek-backend-tg`, `Environment=prod`, `Project=voiceseek`, `Tier=backend` | `$0.00` | Mutable anytime |

> **Step 2 (`Register targets`):** Leave **empty** and click **`Create target group`**.

---

## Critical Post-Create Step (`Attributes` Tab → `Edit`)

Open **`voiceseek-backend-tg` → `Attributes` tab → `Edit`**:
- **Deregistration delay:** **`30`** seconds *(instead of default `300s`; matches `TimeoutStopSec=35` in `voiceseek-backend.service`)*
- **Stickiness:** **Turn ON** (`Load balancer generated cookie`, Duration = **`1` day**)
  - *Why?* Socket.IO begins with an HTTP long-polling handshake before upgrading to WebSocket — without ALB cookie stickiness across multiple Backend EC2 instances, polling requests bounce between nodes and return `400 Session ID unknown`!

---

## Verification & Immediate Next Step
1. Create **`voiceseek-backend-tg`** and save **`Deregistration delay = 30s`** + **`Stickiness = Enabled (1 day)`** under **Attributes**.
2. Send a screenshot — next (`7.1c`) we create **`voiceseek-dialer-tg`** (`:8080`, `$0.00` FREE)!
