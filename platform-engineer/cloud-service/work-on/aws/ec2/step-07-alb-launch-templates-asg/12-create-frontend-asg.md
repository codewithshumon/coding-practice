# Mini-Step 7.4c: Create Frontend Auto Scaling Group (`voiceseek-frontend-asg`)

**Step:** Step 7 — Target Groups, ALBs, Launch Templates & Tiered ASGs (`step-07-alb-launch-templates-asg`)  
**Mini-Step:** `7.4c`  
**Previous:** [11-create-backend-asg.md](./11-create-backend-asg.md) (`voiceseek-backend-asg`)  
**Next:** Step 8 — Cut Over DNS (`voiceseek.shumon.site` → `voiceseek-prod-alb`) & Live End-to-End Verification

---

## Cost Preview (Metered Resource)
- Launches **1 × `t4g.micro`** EC2 instance (`20 GB gp3` EBS) in the Private App Subnets (`~$0.0084/hr` / `~$6.13/mo` compute + `~$1.60/mo` gp3 once Free Tier `750 hrs/mo` shared total is exceeded).

---

## Quick Reference Table (`Create Auto Scaling group` — `voiceseek-frontend-asg`)

| Wizard Step | Exact Console Field Name | Value to Put |
|---|---|---|
| **Step 1: Choose launch template** | **Auto Scaling group name** | `voiceseek-frontend-asg` |
| **Step 1: Choose launch template** | **Launch template** | **`voiceseek-frontend-lt`** (`lt-08e120b4ed216a2a8`, Version `Default (1)`) |
| **Step 2: Network** | **VPC** | **`vpc-0fcfda76ad0940eec`** (`voiceseek-prod-vpc`) |
| **Step 2: Network** | **Availability Zones and subnets** | All 3 **Private App Subnets** (`private-app-2a`, `private-app-2b`, `private-app-2c`) |
| **Step 3: Load balancing** | **Attach to an existing load balancer** | Choose from your load balancer target groups → **`voiceseek-frontend-tg`** (`voiceseek-prod-alb`) |
| **Step 3: VPC Lattice** | **VPC Lattice integration options** | **No VPC Lattice service** |
| **Step 3: Health checks** | **Health check type** | Check **`Turn on Elastic Load Balancing health checks`** |
| **Step 3: Health checks** | **Health check grace period** | **`300`** seconds |
| **Step 4: Group size** | **Desired / Min / Max capacity** | **`1`** / **`1`** / **`3`** |
| **Step 4: Automatic scaling** | **Target tracking scaling policy** | `Average CPU utilization`, Target = **`60`**, Instance warmup = **`180`** seconds |
| **Step 5: Notifications** | **Notifications** | Skip |
| **Step 6: Add tags** | **4 FinOps Tags** | `Name=voiceseek-frontend-asg` (*Tag new instances*: **Unchecked**)<br>`Environment=prod` (**Checked**)<br>`Project=voiceseek` (**Checked**)<br>`Tier=frontend` (**Checked**) |

---

## Verification
1. Wait **2–3 minutes** after clicking **Create Auto Scaling group**.
2. Open **EC2 → Target Groups → `voiceseek-frontend-tg` → Targets** and confirm the instance (`voiceseek-frontend-ec2`) turns green **`Healthy`**.
