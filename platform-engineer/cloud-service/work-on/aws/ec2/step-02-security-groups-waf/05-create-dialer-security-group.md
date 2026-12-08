# Mini-Step 2.1e: Create Dialer Service Security Group (`voiceseek-dialer-sg`)

**Step:** Step 2 — Security Groups, NACLs & WAF (`step-02-security-groups-waf`)  
**Mini-Step:** `2.1e`  
**Previous:** [04-create-internal-alb-security-group.md](./04-create-internal-alb-security-group.md) (`voiceseek-internal-alb-sg` — `sg-0be08d107addfaed4`)  
**Next:** `06-create-rds-proxy-security-group.md` (`voiceseek-rds-proxy-sg`)

---

## Where to Go in the AWS Console

* **Left Sidebar:** In the **VPC** console (from your current `sg-0be08d107addfaed4` page), click **`Security` → `Security groups`** in the left navigation menu, then click the orange **`Create security group`** button in the top-right.
* **Keyboard Shortcut (`Alt+S`):** Press `Alt+S` (`Option+S` on macOS) → type `Security groups` → click **Security groups (VPC)** → click **`Create security group`**.
* **Region Check:** Confirm **`Ohio (us-east-2)`** is selected in the top-right header.

---

## Quick Reference Table

| # | Exact Console Field Name | Value to Put | Cost Impact | Mutability |
|---|---|---|---|---|
| 1 | **Security group name** | `voiceseek-dialer-sg` | Free | Immutable (must recreate to rename) |
| 2 | **Description** | `Allow port 8080 from voiceseek-internal-alb-sg only; zero SSH` | Free | Immutable (must recreate to change) |
| 3 | **VPC** | Click **`×`** to remove Default VPC, then select `vpc-0fcfda76ad0940eec` (`voiceseek-prod-vpc`) | Free | Immutable |
| 4 | **Inbound rules → Rule 1 → Type** | `Custom TCP` | Free | Mutable anytime |
| 5 | **Inbound rules → Rule 1 → Port range** | `8080` | Free | Mutable anytime |
| 6 | **Inbound rules → Rule 1 → Source** | `Custom` → select `sg-0be08d107addfaed4` (`voiceseek-internal-alb-sg`) | Free | Mutable anytime |
| 7 | **Inbound rules → Rule 1 → Description** | `Allow 8080 from Internal ALB` | Free | Mutable anytime |
| 8 | **Outbound rules → Rule 1** | Keep default: **`All traffic`** / `All` / `0.0.0.0/0` | Free | Mutable anytime |
| 9 | **Tags → Tag 1** | Key: `Name` (capital **`N`**) / Value: `voiceseek-dialer-sg` | Free | Mutable anytime |
| 10 | **Tags → Tag 2** | Key: `Environment` / Value: `prod` | Free | Mutable anytime |
| 11 | **Tags → Tag 3** | Key: `Project` / Value: `voiceseek` | Free | Mutable anytime |
| 12 | **Tags → Tag 4** | Key: `Tier` / Value: `private-app` | Free | Mutable anytime |

> [!WARNING]
> **Three Console Traps to Watch Out For:**
> 1. **Remove the pre-selected Default VPC (`×`)** before selecting `vpc-0fcfda76ad0940eec` (`voiceseek-prod-vpc`).
> 2. **Put the port `8080` rule under `Inbound rules`**, NOT `Outbound rules`!
> 3. **Do NOT add SSH (port `22`)!** In production, EC2 instances have zero SSH access; operators connect via AWS SSM Session Manager through the Interface Endpoints created in Step 1.

---

## Field-by-Field Deep Dive

### 1. Security group name
* **Exact Value:** `voiceseek-dialer-sg`
* **Why We Put That Value:** Matches our chained naming pattern (`voiceseek-<tier>-sg`). Every Dialer service EC2 instance in the `private-app` Auto Scaling Group will attach this Security Group.
* **Gotchas / Interview Notes:** Security Group names are **immutable** after creation and must be unique within a VPC.

### 2. Description
* **Exact Value:** `Allow port 8080 from voiceseek-internal-alb-sg only; zero SSH`
* **Why We Put That Value:** Clearly documents both the allowed ingress hop (`voiceseek-internal-alb-sg` on port `8080`) and the zero-SSH security posture.
* **Gotchas / Interview Notes:** Mandatory field (max 255 characters, ASCII only). Also **immutable** after creation.

### 3. VPC
* **Exact Value:** `vpc-0fcfda76ad0940eec` (`voiceseek-prod-vpc`)
* **Why We Put That Value:** Security Groups are VPC-scoped; SG-to-SG referencing only works when both SGs belong to the same VPC (`vpc-0fcfda76ad0940eec`).
* **Gotchas / Interview Notes:** AWS auto-fills the Default VPC (`172.31.0.0/16`). Always click **`×`** first and select `voiceseek-prod-vpc`, otherwise `sg-0be08d107addfaed4` won't appear in the Source dropdown.

### 4–7. Inbound rules (Rule 1)
* **Exact Values:**
  * **Type:** `Custom TCP`
  * **Port range:** `8080`
  * **Source:** `Custom` → `sg-0be08d107addfaed4` (`voiceseek-internal-alb-sg`)
  * **Description:** `Allow 8080 from Internal ALB`
* **Why We Put That Value:**
  * Completes the internal microservice trust chain:
    `Backend EC2 (voiceseek-backend-sg)` → `Internal ALB (voiceseek-internal-alb-sg :8080)` → `Dialer EC2 (voiceseek-dialer-sg :8080)`.
  * By referencing **`sg-0be08d107addfaed4`** instead of a CIDR range (like `10.0.64.0/19`), even a compromised Frontend or Backend EC2 instance **cannot bypass the Internal ALB** to hit Dialer EC2s directly!
  * **Zero SSH (port `22`):** Leaving port `22` closed eliminates brute-force/key-leak exposure. Shell access uses AWS SSM Session Manager (`443` outbound to `ssm` / `ssmmessages` / `ec2messages` PrivateLink endpoints).
* **Gotchas / Interview Notes:**
  * AWS Security Groups are **stateful**: allowing inbound `8080` from `voiceseek-internal-alb-sg` automatically permits return traffic from the Dialer back to the Internal ALB on ephemeral ports.
  * When you type `sg-` in the **Source** box, select **`sg-0be08d107addfaed4 (voiceseek-internal-alb-sg)`** — do NOT accidentally pick `voiceseek-backend-sg` here (Backend talks to the Internal ALB, and the Internal ALB forwards to Dialer).

### 8. Outbound rules
* **Exact Value:** Keep default **`All traffic`** | Protocol **`All`** | Port range **`All`** | Destination **`0.0.0.0/0`**
* **Why We Put That Value:** Dialer EC2 instances initiate outbound connections to:
  * **RDS Proxy (`5432`)** and **ElastiCache Redis (`6379`)** in `data` subnets
  * **PrivateLink Interface Endpoints (`443`)** (Secrets Manager, CloudWatch Logs/Monitoring, SSM) and **S3 Gateway Endpoint (`443`)**
  * **External Telephony / Voice / AI provider APIs (`443` / SIP/TLS)** via `voiceseek-prod-nat-2a`
* **Gotchas / Interview Notes:** In ultra-regulated environments (PCI-DSS / HIPAA), outbound rules are sometimes restricted to specific SGs + `443`. Keeping standard `All traffic 0.0.0.0/0` is standard AWS practice when outbound telephony/SIP ports or dynamic webhooks vary, while strict inbound SG chaining + Data tier SG/NACL enforcement protects internal tiers.

### 9–12. Tags
* **Exact Values:**
  * `Name` = `voiceseek-dialer-sg` (capital **`N`**!)
  * `Environment` = `prod`
  * `Project` = `voiceseek`
  * `Tier` = `private-app`
* **Why We Put That Value:** Capital **`Name`** populates the AWS Console **Name** column automatically; `Tier = private-app` documents which subnet tier owns these EC2 workloads for FinOps and IaC (`Terraform`) audits.

---

## Verification & Immediate Next Step

1. Before clicking **`Create security group`**, double-check:
   * VPC is `vpc-0fcfda76ad0940eec (voiceseek-prod-vpc)`
   * **Inbound rules** has **1 rule**: `Custom TCP | 8080 | sg-0be08d107addfaed4 (voiceseek-internal-alb-sg)` (and NO port `22`)
   * **Outbound rules** has the default `All traffic | 0.0.0.0/0`
   * **Tags** uses capital **`Name`** = `voiceseek-dialer-sg`
2. Click **`Create security group`**.
3. Verify the confirmation banner shows **`voiceseek-dialer-sg`** with a new `sg-...` ID in `vpc-0fcfda76ad0940eec`, then send a screenshot to proceed to **Mini-Step `2.1f`: Create `voiceseek-rds-proxy-sg`**.
