# Mini-Step 7.1c: Create Dialer Target Group (`voiceseek-dialer-tg`) (`$0.00` FREE)

**Step:** Step 7 — Target Groups, ALBs, Launch Templates & Tiered ASGs (`step-07-alb-launch-templates-asg`)  
**Mini-Step:** `7.1c`  
**Previous:** [02-create-backend-target-group.md](./02-create-backend-target-group.md) (`voiceseek-backend-tg` on `:4000`)  
**Next:** `04-create-internal-dialer-alb.md` (`voiceseek-dialer-internal-alb` + update SSM `/voiceseek/prod/dialer-url`)

---

## Quick Reference Table (`Step 1: Specify group details`)

| # | Exact Console Field Name | Value to Put | Cost Impact | Mutability |
|---|---|---|---|---|
| 1 | **Choose a target type** | **`Instances`** | `$0.00` | **Immutable** |
| 2 | **Target group name** | `voiceseek-dialer-tg` | `$0.00` | **Immutable** |
| 3 | **Protocol : Port** | **`HTTP`** : **`8080`** *(matches `voiceseek-dialer-sg` & Go Dialer server)* | `$0.00` | **Immutable** |
| 4 | **IP address type** | **`IPv4`** | `$0.00` | **Immutable** |
| 5 | **VPC** | **`vpc-0fcfda76ad0940eec`** (`voiceseek-prod-vpc`) | `$0.00` | **Immutable** |
| 6 | **Protocol version** | **`HTTP1`** | `$0.00` | **Immutable** |
| 7 | **Health check protocol** | **`HTTP`** | `$0.00` | Mutable anytime |
| 8 | **Health check path** | **`/health`** | `$0.00` | Mutable anytime |
| 9 | **Advanced health check → Health check port** | **`Traffic port`** (`8080`) | `$0.00` | Mutable anytime |
| 10 | **Healthy / Unhealthy threshold** | **`2`** / **`2`** | `$0.00` | Mutable anytime |
| 11 | **Timeout / Interval / Success codes** | **`5`** s / **`15`** s / **`200`** | `$0.00` | Mutable anytime |
| 12 | **Tags** | `Name=voiceseek-dialer-tg`, `Environment=prod`, `Project=voiceseek`, `Tier=dialer` | `$0.00` | Mutable anytime |

> **Step 2 (`Register targets`):** Leave **empty** and click **`Create target group`**.

---

## Post-Create Step (`Attributes` Tab → `Edit`)

Open **`voiceseek-dialer-tg` → `Attributes` tab → `Edit`**:
- **Deregistration delay:** **`30`** seconds *(matches `TimeoutStopSec=35` in `voiceseek-dialer.service` so in-flight Twilio/Telnyx call commands drain cleanly)*
- **Stickiness:** Leave **OFF** *(Dialer handles stateless internal HTTP/campaign calls with Redis state)*

---

## Verification & Immediate Next Step
1. Create **`voiceseek-dialer-tg`** and save **`Deregistration delay = 30s`** under **Attributes**.
2. Send a screenshot — next (`7.2` / `7.3`) we review hourly costs before creating **ALBs** or build the **`$0.00` Launch Templates** first!
