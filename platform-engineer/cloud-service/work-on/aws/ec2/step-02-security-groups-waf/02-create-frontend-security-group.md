# Step 2 — Mini-Step 2.1b: Create Next.js Frontend EC2 Security Group (`voiceseek-frontend-sg`)

**AWS Console Path:** `VPC → Security → Security groups → Create security group` (`us-east-2` / Ohio)  
**Parent Runbook:** [voiceseek-ec2-complete-runbook.md](../voiceseek-ec2-complete-runbook.md) (`Step 2 — Sub-part 2.1`)  
**Purpose:** Create **`voiceseek-frontend-sg`** for our Next.js EC2 Auto Scaling Group in the Private App Subnets. It accepts **ONLY port `3000` from `voiceseek-alb-sg` (`sg-06c3439b0bb22f5bf`)** via **Security Group Chaining**, with **SSH port `22` completely closed**.

---

## Where to Go in the AWS Console

1. **Left Sidebar (Fastest from your current screen):** Under **`Security`**, click **`Security groups`** → click **`Create security group`** (top right).
2. **Top AWS Search Bar (`Alt+S`):** Type **`Security groups`** → click **Security groups** → click **`Create security group`**.

---

## Quick Reference Table (`Create security group` Fields)

| # | Exact AWS Console Field Name | Value to Put | Cost Impact | Mutability |
| :--- | :--- | :--- | :--- | :--- |
| **1** | `Security group name` | `voiceseek-frontend-sg` | `$0` | **No** |
| **2** | `Description` | `Next.js EC2 tier allowing port 3000 ONLY from Public ALB` | `$0` | **No** |
| **3** | `VPC` | `vpc-0fcfda76ad0940eec (voiceseek-prod-vpc)` *(remove Default VPC!)* | `$0` | **No** |
| **4** | `Inbound rule 1 → Type` & `Port range` | `Custom TCP` \| `3000` | `$0` | Yes |
| **5** | `Inbound rule 1 → Source` | `Custom` → select **`sg-06c3439b0bb22f5bf` (`voiceseek-alb-sg`)** | `$0` | Yes |
| **6** | `Inbound rule 1 → Description` | `Next.js 3000 from Public ALB only` | `$0` | Yes |
| **7** | `Outbound rules` | Keep default (`All traffic → 0.0.0.0/0`) | `$0` | Yes |
| **8** | `Tags` | `Name = voiceseek-frontend-sg`, `Tier = private-app` | `$0` | Yes |

*(Double-check: **ZERO** port `22` SSH rules!)*

---

## Field-by-Field Deep Dive (With Production & Interview Details)

### Field 1, 2 & 3: `Security group name`, `Description`, `VPC`
* **Exact Values:** `voiceseek-frontend-sg`, `Next.js EC2 tier allowing port 3000 ONLY from Public ALB`, `vpc-0fcfda76ad0940eec (voiceseek-prod-vpc)`.
* **Gotcha:** Always remove the Default VPC (`×`) first—if you accidentally create `voiceseek-frontend-sg` in the Default VPC, `voiceseek-alb-sg` (`sg-06c3439b0bb22f5bf`) won't even appear in the Source dropdown!

---

### Field 4, 5 & 6: `Inbound rules` (Security Group Chaining — `TCP 3000` from `voiceseek-alb-sg`)
* **Exact Rule:**
  * `Type`: **`Custom TCP`**
  * `Port range`: **`3000`**
  * `Source type`: **`Custom`** → click the search box and select **`sg-06c3439b0bb22f5bf | voiceseek-alb-sg`**
  * `Description`: `Next.js 3000 from Public ALB only`
* **Why Reference `sg-06c3439b0bb22f5bf` Instead of a Subnet CIDR (`10.0.0.0/20`)? (Top Interview Question!):**
  1. **ALB IPs Change Dynamically:** An ALB automatically scales and rotates its ENIs and private IPs across your Public Subnets (`10.0.0.0/20`, `16.0/20`, `32.0/20`). Referencing `voiceseek-alb-sg` automatically tracks **every** ALB node IP forever!
  2. **Zero-Trust Micro-Segmentation:** If you used the whole subnet CIDR `10.0.0.0/20`, *any* resource ever placed in a Public Subnet could hit port `3000`. Referencing `sg-06c3439b0bb22f5bf` guarantees **ONLY the Public ALB** can ever connect to Next.js `:3000`!
* **Why Port `22` (SSH) Is Closed:**
  * In modern AWS production, we **never open port `22`**—engineers connect via **AWS SSM Session Manager** over HTTPS (`443`) using the PrivateLink endpoints (`ssm`, `ssmmessages`, `ec2messages`) we built in Step 1!

---

### Field 7: `Outbound rules`
* **Exact Value:** Keep default (`All traffic → 0.0.0.0/0`).
* **Why:** Lets Next.js EC2s talk outbound to `SSM`/`CloudWatch` endpoints (`443`), `NestJS` API (via ALB or internal call), and OS package mirrors. *(Because Security Groups are stateful, replies back to the ALB on port `3000` are automatically allowed even without matching outbound rules.)*

---

### Field 8: `Tags`
* **Exact Values:** `Name = voiceseek-frontend-sg`, `Tier = private-app`.

---

## Verification & Immediate Next Step

1. Click **`Create security group`**.
2. Verify `voiceseek-frontend-sg` has **1 Inbound rule** (`TCP 3000` from `sg-06c3439b0bb22f5bf`) and **0 SSH rules**.
3. **Next Mini-Step (2.1c):** Create **`voiceseek-backend-sg`** for NestJS (`TCP 4000` from `voiceseek-alb-sg`)!
