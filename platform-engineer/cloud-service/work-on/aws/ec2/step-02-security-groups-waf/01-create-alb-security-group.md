# Step 2 — Mini-Step 2.1a: Create Public ALB Security Group (`voiceseek-alb-sg`)

**AWS Console Path:** `VPC → Security → Security groups → Create security group` (`us-east-2` / Ohio)  
**Parent Runbook:** [voiceseek-ec2-complete-runbook.md](../voiceseek-ec2-complete-runbook.md) (`Step 2 — Sub-part 2.1`)  
**Purpose:** Create the front-door firewall **`voiceseek-alb-sg`** for our internet-facing **Application Load Balancer (ALB)**. We build Security Groups **front-to-back** (`ALB → App → Internal ALB → Dialer → RDS Proxy → DB`) so every downstream Security Group can reference its upstream Security Group ID cleanly!

---

## Where to Go in the AWS Console

1. **Left Sidebar (Fastest from your current VPC screen):** Look under **`Security`** (above `PrivateLink and Lattice`) → click **`Security groups`** → click the black **`Create security group`** button (top right).
2. **Top AWS Search Bar (`Alt+S`):** Type **`Security groups`** → click **Security groups** *(VPC or EC2)* → click **`Create security group`**.

---

## Quick Reference Table (`Create security group` Fields)

| # | Exact AWS Console Field Name | Value to Put | Cost Impact | Mutability |
| :--- | :--- | :--- | :--- | :--- |
| **1** | `Security group name` | `voiceseek-alb-sg` | `$0` | **No** |
| **2** | `Description` | `Public ALB ingress for HTTP 80 and HTTPS 443` | `$0` | **No** |
| **3** | `VPC` | `vpc-0fcfda76ad0940eec (voiceseek-prod-vpc)` *(remove Default VPC!)* | `$0` | **No** |
| **4** | `Inbound rule 1` | `HTTP` (`TCP 80`) \| Source: `Anywhere-IPv4` (`0.0.0.0/0`) \| Desc: `HTTP redirect to HTTPS` | `$0` | Yes |
| **5** | `Inbound rule 2` | `HTTPS` (`TCP 443`) \| Source: `Anywhere-IPv4` (`0.0.0.0/0`) \| Desc: `HTTPS public traffic` | `$0` | Yes |
| **6** | `Outbound rules` | Keep default (`All traffic → 0.0.0.0/0`) *(tighten later to `frontend-sg`/`backend-sg` if desired)* | `$0` | Yes |
| **7** | `Tags` | `Name = voiceseek-alb-sg`, `Tier = public-edge` | `$0` | Yes |

---

## Field-by-Field Deep Dive (With Production & Interview Details)

### Field 1 & 2: `Security group name` & `Description`
* **Exact Field Names:** `Security group name` and `Description`
* **Exact Values to Put:**
  * `Security group name`: `voiceseek-alb-sg`
  * `Description`: `Public ALB ingress for HTTP 80 and HTTPS 443`
* **Why:** Clear naming (`<project>-<component>-sg`). Remember both fields are **immutable** once created.

---

### Field 3: `VPC`
* **Exact Field Name:** `VPC`
* **Exact Value to Put:** **`vpc-0fcfda76ad0940eec (voiceseek-prod-vpc)`**
* **CRITICAL GOTCHA:** Always click **`×`** to remove the pre-selected Default VPC (`vpc-0c080b001109cbbe6`) before selecting `voiceseek-prod-vpc`!

---

### Field 4 & 5: `Inbound rules` (`HTTP 80` + `HTTPS 443`)
* **Exact Rules to Add (`Add rule` twice):**
  1. `Type`: **`HTTP`** (`TCP 80`) | `Source`: **`Anywhere-IPv4`** (`0.0.0.0/0`) | `Description`: `HTTP redirect to HTTPS`
  2. `Type`: **`HTTPS`** (`TCP 443`) | `Source`: **`Anywhere-IPv4`** (`0.0.0.0/0`) | `Description`: `HTTPS public traffic`
* **Why Keep Port `80` Open on the ALB?**
  * Not to serve unencrypted traffic—our ALB's `HTTP:80` listener immediately sends a **`301 Permanent Redirect` to `HTTPS:443`** so users who type `voiceseek.shumon.site` without `https://` get upgraded automatically!
* **Enterprise CloudFront Security Hardening (Interview Gold!):**
  * When you place **Amazon CloudFront** in front of an ALB (Step 7), attackers could try bypassing CloudFront + WAF by hitting the ALB's `.elb.amazonaws.com` DNS name directly!
  * To block ALB bypass in production: replace `0.0.0.0/0` on `voiceseek-alb-sg` with AWS's **CloudFront Origin-Facing Managed Prefix List** (`com.amazonaws.global.cloudfront.origin-facing`) + add a secret custom header (`X-Origin-Verify`) checked by an ALB Listener Rule!

---

### Field 6: `Outbound rules`
* **Exact Value to Put:** Keep default (`All traffic → 0.0.0.0/0`) for now.
* **Production Hardening Note:** Once `voiceseek-frontend-sg` (`:3000`) and `voiceseek-backend-sg` (`:4000`) are created in the next mini-steps, ultra-strict teams remove `All traffic` outbound on `voiceseek-alb-sg` and restrict outbound strictly to `TCP 3000 → voiceseek-frontend-sg` and `TCP 4000 → voiceseek-backend-sg`! *(Remember: Security Groups are stateful, so return traffic to `0.0.0.0/0` clients on `:443` doesn't need an outbound rule!)*

---

### Field 7: `Tags`
* **Exact Values to Put:** Click **`Add new tag`** → Key: `Name`, Value: `voiceseek-alb-sg` (and optionally `Tier = public-edge`).

---

## Verification & Immediate Next Step

1. Click **`Create security group`**.
2. Verify `voiceseek-alb-sg` shows `VPC ID = vpc-0fcfda76ad0940eec` and `Inbound rules = 2` (`HTTP 80` + `HTTPS 443`).
3. **Next Mini-Step (2.1b):** Create **`voiceseek-frontend-sg`** (Next.js `:3000`) and **`voiceseek-backend-sg`** (NestJS `:4000`) referencing `voiceseek-alb-sg` — with **port `22` completely closed**!
