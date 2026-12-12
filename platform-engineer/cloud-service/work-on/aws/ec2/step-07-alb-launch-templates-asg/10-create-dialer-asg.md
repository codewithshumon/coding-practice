# Mini-Step 7.4a: Create Dialer Auto Scaling Group (`voiceseek-dialer-asg`)

**Step:** Step 7 — Target Groups, ALBs, Launch Templates & Tiered ASGs (`step-07-alb-launch-templates-asg`)  
**Mini-Step:** `7.4a`  
**Previous:** [09-create-public-alb-and-routing.md](./09-create-public-alb-and-routing.md) (`voiceseek-prod-alb` + `/api/v1/*` path rules + `voiceseek-prod-waf`)  
**Next:** `11-create-backend-asg.md` (`voiceseek-backend-asg` + `prisma migrate deploy` via SSM)

> [!WARNING]
> **Cost Preview (EC2 Compute):**
> * Each running **`t4g.micro`** instance is `~$0.0084/hr` (`~$0.20/day`, covered up to `750 hrs/mo` under Free Tier / Free Plan).
> * Starting with **`Desired = 1, Min = 1, Max = 3`** keeps all 3 tiers (`dialer`, `backend`, `frontend`) running for `~$0.025/hr` combined — and you can set **`Desired = 0, Min = 0`** anytime to pause EC2 billing in seconds without deleting anything!

---

## Why Boot `Dialer` → `Backend` → `Frontend` in Order?
1. **`voiceseek-dialer-asg` (`7.4a`)** boots first and registers healthy on **`voiceseek-dialer-internal-alb:8080`**.
2. **`voiceseek-backend-asg` (`7.4b`)** boots second, reads `/voiceseek/prod/dialer-url` from SSM, passes `/health`, and gives us SSM shell access to run `prisma migrate deploy` once against RDS.
3. **`voiceseek-frontend-asg` (`7.4c`)** boots last and connects to your live Backend + Public ALB.

---

## Where to Go in the AWS Console

1. In the left EC2 sidebar at the very bottom under **Auto Scaling**, click **`Auto Scaling Groups`**.
2. Click **`Create Auto Scaling group`**.

---

## Quick Reference Table (`Create Auto Scaling group` — `voiceseek-dialer-asg`)

| Wizard Step | Exact Console Field Name | Value to Put |
|---|---|---|
| **Step 1: Name & LT** | **Auto Scaling group name** | `voiceseek-dialer-asg` |
| **Step 1: Name & LT** | **Launch template** | **`voiceseek-dialer-lt`** (`lt-03c31f07b1ae17f2c`, Version **`Latest`** or `Default (1)`) |
| **Step 2: Network** | **VPC** | **`vpc-0fcfda76ad0940eec`** (`voiceseek-prod-vpc`) |
| **Step 2: Network** | **Availability Zones and subnets** | Select ALL 3 **Private App Subnets** (NEVER Public or Data!):<br>• `subnet-01c81ad9f5f5ce5e1` (`voiceseek-prod-private-app-2a`)<br>• `subnet-0ee67bec3187b3304` (`voiceseek-prod-private-app-2b`)<br>• `subnet-0e410e4e75c97b88c` (`voiceseek-prod-private-app-2c`) |
| **Step 2: Network** | **Instance type requirements** | Keep **Adhere to launch template (`t4g.micro`)** *(eligible for 750h Free Tier!)* |
| **Step 3: Load balancing** | **Load balancing** | **`Attach to an existing load balancer`** → **Choose from your load balancer target groups** → **`voiceseek-dialer-tg`** |
| **Step 3: Health checks** | **Health check type** | Check **`Turn on Elastic Load Balancing health checks`** *(in addition to EC2!)* |
| **Step 3: Health checks** | **Health check grace period** | **`180`** seconds *(gives User-Data enough time on first boot to download & start systemd!)* |
| **Step 4: Group size** | **Desired / Min / Max capacity** | Desired: **`1`** \| Min: **`1`** \| Max: **`3`** *(Scale up Min=`2` for true Multi-AZ HA later!)* |
| **Step 4: Scaling** | **Target tracking policy** | `Target tracking scaling policy` → Metric: **`Average CPU utilization`**, Target: **`60`**, Instance warmup: **`180`** s |
| **Step 4: Maintenance** | **Instance maintenance policy** | Keep default (`No policy` or `Launch before terminating`) |
| **Step 5: Notifications** | **Notifications** | Skip (leave blank) |
| **Step 6: Tags** | **4 FinOps Tags** *(Check `Tag new instances`!)* | `Name=voiceseek-dialer-asg`, `Environment=prod`, `Project=voiceseek`, `Tier=dialer` *(Note: do NOT add `Role` here if `voiceseek-dialer-lt` already sets `Role=dialer`, or both match identically!)* |

> [!IMPORTANT]
> **KMS Encrypted Golden AMI Requirement (`Client.InvalidKMSKey.InvalidState` Fix):**
> Because `ami-096aab03fcd2eeab9` is encrypted with your Customer-Managed Key **`voiceseek-prod-kms`**, AWS **requires** `AWSServiceRoleForAutoScaling` (`/aws-service-role/autoscaling.amazonaws.com`) to be added under **`KMS → Customer managed keys → voiceseek-prod-kms → Key policy → Key users`**. Without it, ASG launches fail immediately with `Client.InvalidKMSKey.InvalidState`.

