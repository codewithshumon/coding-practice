# Mini-Step 7.4b: Create Backend Auto Scaling Group (`voiceseek-backend-asg`) & Run Prisma Migrations

**Step:** Step 7 — Target Groups, ALBs, Launch Templates & Tiered ASGs (`step-07-alb-launch-templates-asg`)  
**Mini-Step:** `7.4b`  
**Previous:** [10-create-dialer-asg.md](./10-create-dialer-asg.md) (`voiceseek-dialer-asg`)  
**Next:** `12-create-frontend-asg.md` (`voiceseek-frontend-asg`)

---

## Quick Reference Table (`Create Auto Scaling group` — `voiceseek-backend-asg`)

| Wizard Step | Exact Console Field Name | Value to Put |
|---|---|---|
| **Step 1: Name & LT** | **Auto Scaling group name** | `voiceseek-backend-asg` |
| **Step 1: Name & LT** | **Launch template** | **`voiceseek-backend-lt`** (`lt-036f48c8aa0b1db03`, Version `Default (1)`) |
| **Step 2: Network** | **VPC** | **`vpc-0fcfda76ad0940eec`** (`voiceseek-prod-vpc`) |
| **Step 2: Network** | **Subnets** | All 3 **Private App Subnets** (`private-app-2a`, `private-app-2b`, `private-app-2c`) |
| **Step 3: Load balancing** | **Attach to an existing LB** | Choose target group → **`voiceseek-backend-tg`** (`voiceseek-prod-alb`) |
| **Step 3: Health checks** | **Health check type** | Check **`Turn on Elastic Load Balancing health checks`** |
| **Step 3: Health checks** | **Health check grace period** | **`300`** seconds |
| **Step 4: Group size** | **Desired / Min / Max capacity** | **`1`** / **`1`** / **`3`** |
| **Step 4: Scaling** | **Target tracking policy** | `Average CPU utilization`, Target = **`60`**, Instance warmup = **`180`** s |
| **Step 5: Notifications** | **Notifications** | Skip |
| **Step 6: Tags** | **4 FinOps Tags** | `Name=voiceseek-backend-asg` (`Tag new instances: No`), `Environment=prod` (`Yes`), `Project=voiceseek` (`Yes`), `Tier=backend` (`Yes`) |

---

## Critical Post-Boot Step: Run Prisma Database Migrations Once (via SSM Session Manager)

As soon as **`voiceseek-backend-tg → Targets`** turns **`Healthy`**:
1. Open **EC2 → Instances** → select `voiceseek-backend-ec2` → click **`Connect` → `Session Manager` tab → `Connect`**.
2. Run migrations safely using RAM-only env variables from `/run/voiceseek/backend.env` *(zero secrets touched on disk)*:

```bash
sudo -u voiceseek bash -c 'set -a && source /run/voiceseek/backend.env && set +a && cd /opt/voiceseek/backend && npx prisma migrate deploy'
```
3. Confirm **`All migrations have been successfully applied`**, then exit SSM (`exit`).
