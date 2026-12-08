# Step 2 — Mini-Step 2.1d: Create Internal Dialer ALB Security Group (`voiceseek-internal-alb-sg`)

**AWS Console Path:** `VPC → Security → Security groups → Create security group` (`us-east-2` / Ohio)  
**Parent Runbook:** [voiceseek-ec2-complete-runbook.md](../voiceseek-ec2-complete-runbook.md) (`Step 2 — Sub-part 2.1`)  
**Purpose:** Create **`voiceseek-internal-alb-sg`** for the **Internal Application Load Balancer** that distributes NestJS requests evenly across your Go Power Dialer EC2 instances (`:8080`) inside the Private App Subnets—completely invisible from the public internet.

---

## Where to Go in the AWS Console

1. **Left Sidebar (Fastest from your current screen):** Under **`Security`**, click **`Security groups`** → click **`Create security group`** (top right).
2. **Top AWS Search Bar (`Alt+S`):** Type **`Security groups`** → click **Security groups** → click **`Create security group`**.

---

## Quick Reference Table (`Create security group` Fields)

| # | Exact AWS Console Field Name | Value to Put | Cost Impact | Mutability |
| :--- | :--- | :--- | :--- | :--- |
| **1** | `Security group name` | `voiceseek-internal-alb-sg` | `$0` | **No** |
| **2** | `Description` | `Internal ALB for Go Dialer allowing port 8080 ONLY from NestJS Backend` | `$0` | **No** |
| **3** | `VPC` | `vpc-0fcfda76ad0940eec (voiceseek-prod-vpc)` *(remove Default VPC!)* | `$0` | **No** |
| **4** | `Inbound rule 1 → Type` & `Port range` | `Custom TCP` \| `8080` | `$0` | Yes |
| **5** | `Inbound rule 1 → Source` | `Custom` → select **`sg-059f3405bc4294f68` (`voiceseek-backend-sg`)** | `$0` | Yes |
| **6** | `Inbound rule 1 → Description` | `Allow NestJS Backend to call Internal Dialer ALB` | `$0` | Yes |
| **7** | `Outbound rules` | Keep default (`All traffic → 0.0.0.0/0`) | `$0` | Yes |
| **8** | `Tags` | `Name = voiceseek-internal-alb-sg`, `Tier = private-app` | `$0` | Yes |

---

## Field-by-Field Deep Dive (With Production & Interview Details)

### Field 1, 2 & 3: `Security group name`, `Description`, `VPC`
* **Exact Values:** `voiceseek-internal-alb-sg`, `Internal ALB for Go Dialer allowing port 8080 ONLY from NestJS Backend`, `vpc-0fcfda76ad0940eec (voiceseek-prod-vpc)`.
* **Why an Internal ALB Exists in Real Microservice Production:**
  * In a traditional EC2 Auto Scaling Group, Go Dialer EC2 instances scale up/down (`2 → 10`) with changing private IPs.
  * Placing an **Internal ALB (`scheme: internal`)** in your Private App Subnets gives NestJS **one stable internal DNS endpoint** (`internal-voiceseek-dialer-...us-east-2.elb.amazonaws.com:8080`) with automatic health checks, Multi-AZ failover, and zero public internet exposure!
  * *(Even Next.js frontend instances cannot reach the Internal ALB because `Inbound rules` allow ONLY `voiceseek-backend-sg`!)*

---

### Field 4, 5 & 6: `Inbound rules` (`TCP 8080` from `voiceseek-backend-sg`)
* **Exact Rule:**
  * `Type`: **`Custom TCP`**
  * `Port range`: **`8080`**
  * `Source`: `Custom` → **`sg-059f3405bc4294f68` (`voiceseek-backend-sg`)**
  * `Description`: `Allow NestJS Backend to call Internal Dialer ALB`

---

### Field 7 & 8: `Outbound rules` & `Tags`
* **Outbound rules:** Keep `All traffic → 0.0.0.0/0` (forwards traffic to Go Dialer `:8080`).
* **Tags:** Key = **`Name`** (capital `N`), Value = **`voiceseek-internal-alb-sg`**.

---

## Verification & Immediate Next Step

1. Click **`Create security group`**.
2. Verify `voiceseek-internal-alb-sg` shows `Inbound rules = 1` (`TCP 8080` from `sg-059f3405bc4294f68`).
3. **Next Mini-Step (2.1e):** Create **`voiceseek-dialer-sg`** for the Go Power Dialer EC2 ASG (`TCP 8080` ONLY from `voiceseek-internal-alb-sg`)!
