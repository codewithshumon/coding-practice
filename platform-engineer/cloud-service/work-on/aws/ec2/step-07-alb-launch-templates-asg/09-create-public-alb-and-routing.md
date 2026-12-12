# Mini-Step 7.3c: Create Public ALB (`voiceseek-prod-alb`), HTTPS Redirect, Path Rules & WAFv2

**Step:** Step 7 — Target Groups, ALBs, Launch Templates & Tiered ASGs (`step-07-alb-launch-templates-asg`)  
**Mini-Step:** `7.3c`  
**Previous:** [08-request-acm-certificate.md](./08-request-acm-certificate.md) (Reused existing Issued ACM wildcard cert `e6fc8712-45f4-45dc-8948-db01464c5246` for `shumon.site` + `*.shumon.site`)  
**Next:** `10-create-auto-scaling-groups.md` (`voiceseek-dialer-asg`, `voiceseek-backend-asg`, `voiceseek-frontend-asg`)

> [!WARNING]
> **Cost Preview (Metered Resource):**
> * `voiceseek-prod-alb` adds a 2nd ALB (`~$0.0225/hr` = `~$0.54/day` + LCU; total across both ALBs shares the `750 hrs/mo` AWS Free Tier ELB allowance if eligible). Deleting either ALB stops hourly billing immediately.

---

## Where to Go in the AWS Console

1. First, quickly align SSM **`/voiceseek/prod/frontend/api-url`** (`Standard`, `$0.00`) so it matches your `*.shumon.site` wildcard cert without needing a 2nd subdomain:
   - Press **`Alt+S`** → **`Parameter Store`** → edit `/voiceseek/prod/frontend/api-url` → change `https://api.voiceseek.shumon.site` → **`https://voiceseek.shumon.site`** → **Save changes**.
2. Next, press **`Alt+S`** → **`Load Balancers`** (`EC2` → `Ohio / us-east-2`) → click **`Create load balancer`** → under **Application Load Balancer**, click **`Create`**.

---

## Quick Reference Table (`Create Application Load Balancer`)

| Section | Exact Console Field Name | Value to Put |
|---|---|---|
| **Basic configuration** | **Load balancer name** | `voiceseek-prod-alb` |
| **Basic configuration** | **Scheme** | **`Internet-facing`** *(CRITICAL — receives public HTTPS traffic!)* |
| **Basic configuration** | **IP address type** | **`IPv4`** |
| **Network mapping** | **VPC** | **`vpc-0fcfda76ad0940eec`** (`voiceseek-prod-vpc`) |
| **Network mapping** | **Availability Zones & Subnets** | Check all 3 AZs with **Public Subnets** *(NEVER Private App!)*:<br>• **`us-east-2a`** → `subnet-0a47e53997ce3affb` (`voiceseek-prod-public-2a`)<br>• **`us-east-2b`** → `subnet-091b511eed594bce3` (`voiceseek-prod-public-2b`)<br>• **`us-east-2c`** → `subnet-02ec9397a112d427e` (`voiceseek-prod-public-2c`) |
| **Security groups** | **Security groups** | Remove `default` (`×`) → select **`sg-06c3439b0bb22f5bf` (`voiceseek-alb-sg`)** |
| **Listener 1** | **Protocol : Port** | **`HTTPS`** : **`443`** |
| **Listener 1** | **Default action** | Forward to target group → **`voiceseek-frontend-tg`** |
| **Listener 1** | **Security policy** | **`ELBSecurityPolicy-TLS13-1-2-2021-06`** |
| **Listener 1** | **Default SSL/TLS certificate** | **From ACM** → **`e6fc8712-45f4-45dc-8948-db01464c5246`** (`shumon.site` / `*.shumon.site`) |
| **Listener 2 (`Add listener`)** | **Protocol : Port** | **`HTTP`** : **`80`** |
| **Listener 2** | **Default action** | **Redirect to URL** → **`HTTPS`** : **`443`**, **`301 - Permanently moved`** |
| **Service integrations** | **AWS WAF** | **Checked** → attach existing Web ACL **`voiceseek-prod-waf`** |
| **Tags** | **4 FinOps Tags** | `Name=voiceseek-prod-alb`, `Environment=prod`, `Project=voiceseek`, `Tier=edge` |

---

## Post-Create Step (`7.3c-2`): Add Backend Path Routing Rules on `HTTPS:443`

Once `voiceseek-prod-alb` is created, open its **`HTTPS:443` listener → `Manage rules` → `Add rule`** (Priority `10`):
- **Condition (`Path`):**
  - `/api/v1/*`
  - `/webhooks/*`
  - `/socket.io/*`
  - `/health`
- **Action:** Forward to target group → **`voiceseek-backend-tg`** (with **Target group stickiness = ON** for Socket.IO!).
- *(All Next.js UI & BFF routes like `/` and `/api/calls` fall through to the default rule → `voiceseek-frontend-tg`!)*
