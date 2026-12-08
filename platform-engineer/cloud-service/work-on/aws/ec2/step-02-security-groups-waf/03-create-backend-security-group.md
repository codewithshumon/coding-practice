# Step 2 — Mini-Step 2.1c: Create NestJS Backend EC2 Security Group (`voiceseek-backend-sg`)

**AWS Console Path:** `VPC → Security → Security groups → Create security group` (`us-east-2` / Ohio)  
**Parent Runbook:** [voiceseek-ec2-complete-runbook.md](../voiceseek-ec2-complete-runbook.md) (`Step 2 — Sub-part 2.1`)  
**Purpose:** Create **`voiceseek-backend-sg`** for our NestJS API + Socket.IO EC2 Auto Scaling Group in the Private App Subnets. It accepts **ONLY port `4000`** from **`voiceseek-alb-sg`** (for `/api/v1/*`, `/webhooks/*`, `/socket.io/*`) and **`voiceseek-frontend-sg`** (for internal Next.js BFF calls), with **SSH port `22` completely closed**.

---

## Where to Go in the AWS Console

1. **Left Sidebar (Fastest from your current screen):** Under **`Security`**, click **`Security groups`** → click **`Create security group`** (top right).
2. **Top AWS Search Bar (`Alt+S`):** Type **`Security groups`** → click **Security groups** → click **`Create security group`**.

---

## Quick Reference Table (`Create security group` Fields)

| # | Exact AWS Console Field Name | Value to Put | Cost Impact | Mutability |
| :--- | :--- | :--- | :--- | :--- |
| **1** | `Security group name` | `voiceseek-backend-sg` | `$0` | **No** |
| **2** | `Description` | `NestJS EC2 tier allowing port 4000 ONLY from Public ALB and Frontend` | `$0` | **No** |
| **3** | `VPC` | `vpc-0fcfda76ad0940eec (voiceseek-prod-vpc)` *(remove Default VPC!)* | `$0` | **No** |
| **4** | `Inbound rule 1` | `Custom TCP` \| `4000` \| Source: **`sg-06c3439b0bb22f5bf` (`voiceseek-alb-sg`)** \| `NestJS 4000 from Public ALB` | `$0` | Yes |
| **5** | `Inbound rule 2` | `Custom TCP` \| `4000` \| Source: **`sg-07c9203d516c66299` (`voiceseek-frontend-sg`)** \| `NestJS 4000 from Next.js BFF` | `$0` | Yes |
| **6** | `Outbound rules` | Keep default (`All traffic → 0.0.0.0/0`) | `$0` | Yes |
| **7** | `Tags` | `Name = voiceseek-backend-sg`, `Tier = private-app` | `$0` | Yes |

*(Double-check: **ZERO** port `22` SSH rules, and Tag Key uses capital **`N`** in **`Name`**!)*

---

## Field-by-Field Deep Dive (With Production & Interview Details)

### Field 1, 2 & 3: `Security group name`, `Description`, `VPC`
* **Exact Values:** `voiceseek-backend-sg`, `NestJS EC2 tier allowing port 4000 ONLY from Public ALB and Frontend`, `vpc-0fcfda76ad0940eec (voiceseek-prod-vpc)`.
* **Gotcha:** Always click **`×`** to remove the Default VPC first!

---

### Field 4 & 5: `Inbound rules` (Two Chained Upstream Sources on Port `4000`)
* **Rule 1 (`voiceseek-alb-sg` → `:4000`):**
  * Allows Public ALB (`sg-06c3439b0bb22f5bf`) to forward `/api/v1/*`, `/webhooks/*`, and `/socket.io/*` WebSocket upgrades directly to NestJS.
* **Rule 2 (`voiceseek-frontend-sg` → `:4000`):**
  * Allows Next.js SSR / BFF route handlers (`/api/auth/*`, `/api/calls/*`) to call NestJS directly inside the VPC (or via an internal ALB) without looping back out to the public internet (**hairpinning**).
* **Why Port `22` (SSH) Is Closed:** All administration uses **SSM Session Manager** over HTTPS (`443`).

---

### Field 6 & 7: `Outbound rules` & `Tags`
* **Outbound rules:** Keep `All traffic → 0.0.0.0/0` (NestJS needs outbound `443` to Twilio/Telnyx/OpenAI/Stripe/SSM/Secrets Manager, `8080` to Go Dialer Internal ALB, `5432` to RDS Proxy/RDS, and `6379` to ElastiCache).
* **Tags:** Key = **`Name`** (capital `N`!), Value = **`voiceseek-backend-sg`**.

---

## Verification & Immediate Next Step

1. Click **`Create security group`**.
2. Verify `voiceseek-backend-sg` has **2 Inbound rules** (`TCP 4000` from `sg-06c3439b0bb22f5bf` and `sg-07c9203d516c66299`) and **0 SSH rules**.
3. **Next Mini-Step (2.1d):** Create **`voiceseek-internal-alb-sg`** and **`voiceseek-dialer-sg`** for the Go Power Dialer tier (`:8080`)!
