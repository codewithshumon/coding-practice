# Mini-Step 7.3a: Create Internal Dialer ALB (`voiceseek-dialer-internal-alb`) & Save SSM `/voiceseek/prod/dialer-url`

**Step:** Step 7 — Target Groups, ALBs, Launch Templates & Tiered ASGs (`step-07-alb-launch-templates-asg`)  
**Mini-Step:** `7.3a`  
**Previous:** [06-create-dialer-launch-template.md](./06-create-dialer-launch-template.md) (`voiceseek-dialer-lt`)  
**Next:** `08-create-acm-and-public-alb.md` (`voiceseek-prod-alb` + WAFv2 association)

> [!WARNING]
> **Cost Preview (Metered Resource):**
> * Creating an Application Load Balancer begins hourly billing (`~$0.0225/hour` = `~$0.54/day` / `~$16.43/month` + LCU, covered up to `750 hrs/mo` total under AWS 12-month ELB Free Tier or Free Plan credits). Deleting an ALB stops billing immediately.

---

## Where to Go in the AWS Console

1. In the left EC2 menu under **Load Balancing**, click **`Load Balancers`**.
2. Confirm **`US East (Ohio) us-east-2`** in the top-right.
3. Click **`Create load balancer`** → under **Application Load Balancer**, click **`Create`**.

---

## Quick Reference Table (`Create Application Load Balancer`)

| Section | Exact Console Field Name | Value to Put |
|---|---|---|
| **Basic configuration** | **Load balancer name** | `voiceseek-dialer-internal-alb` |
| **Basic configuration** | **Scheme** | **`Internal`** *(CRITICAL — zero public IP!)* |
| **Basic configuration** | **Load balancer IP address type** | **`IPv4`** |
| **Network mapping** | **VPC** | **`vpc-0fcfda76ad0940eec`** (`voiceseek-prod-vpc`) |
| **Network mapping** | **Availability Zones & Subnets** | Check all 3 AZs with **Private App Subnets**:<br>• **`us-east-2a`** → `subnet-01c81ad9f5f5ce5e1` (`voiceseek-prod-private-app-2a`)<br>• **`us-east-2b`** → `subnet-0ee67bec3187b3304` (`voiceseek-prod-private-app-2b`)<br>• **`us-east-2c`** → `subnet-0e410e4e75c97b88c` (`voiceseek-prod-private-app-2c`) |
| **Security groups** | **Security groups** | Click **`×`** to remove `default` → select **`sg-0be08d107addfaed4` (`voiceseek-internal-alb-sg`)** |
| **Listeners and routing** | **Protocol : Port** | **`HTTP`** : **`8080`** |
| **Listeners and routing** | **Default action** | **Forward to target group** → **`voiceseek-dialer-tg`** |
| **Tags** | **4 FinOps Tags** | `Name=voiceseek-dialer-internal-alb`, `Environment=prod`, `Project=voiceseek`, `Tier=dialer` |

*(Do NOT attach AWS WAF to the Internal ALB — WAF is only for the Public ALB!)*

---

## Post-Create Step: Save DNS Name into SSM Parameter Store (`/voiceseek/prod/dialer-url`)

Once **`voiceseek-dialer-internal-alb`** shows **`Active`**, copy its **DNS name** (e.g., `internal-voiceseek-dialer-internal-alb-1234567890.us-east-2.elb.amazonaws.com`):

1. Press **`Alt+S`** → **`Parameter Store`** → click **`Create parameter`**.
2. Fill:
   - **Name:** `/voiceseek/prod/dialer-url`
   - **Tier:** **`Standard`** (`$0.00` FREE)
   - **Type:** **`String`**
   - **Data type:** `text`
   - **Value:** `http://<your-internal-alb-dns-name>:8080` *(no trailing slash!)*
3. Click **`Create parameter`**.
   - *Why?* When Backend EC2 instances boot in Step `7.5`, `fetch-secrets.sh` reads `/voiceseek/prod/dialer-url` and injects `DIALER_SERVICE_URL=http://<internal-alb-dns>:8080` into RAM-only `/run/voiceseek/backend.env`!
