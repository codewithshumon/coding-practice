# Step 1 — Mini-Step 1.3b: Create Security Group for PrivateLink Interface Endpoints (`voiceseek-vpce-sg`)

**AWS Console Path:** `VPC → Security → Security groups → Create security group` (`us-east-2` / Ohio)  
**Parent Runbook:** [voiceseek-ec2-complete-runbook.md](../voiceseek-ec2-complete-runbook.md) (`Step 1 — Sub-part 1.3`)  
**Purpose:** Create a dedicated Security Group **`voiceseek-vpce-sg`** allowing **Inbound `HTTPS (TCP 443)`** from `voiceseek-prod-vpc` (`10.0.0.0/16`) before creating our **PrivateLink Interface Endpoints** (`ssm`, `ssmmessages`, `ec2messages`, `secretsmanager`, `logs`, `monitoring`).

---

## Where to Go in the AWS Console

1. **Left Sidebar (Fastest from your current Endpoints screen):** Scroll up slightly in the left VPC sidebar under **`Security`** (right above `PrivateLink and Lattice`) → click **`Security groups`** → click the black **`Create security group`** button (top right).
2. **Top AWS Search Bar (`Alt+S`):** Type **`Security groups`** → click **Security groups** *(VPC or EC2)* → click **`Create security group`**.

---

## Quick Reference Table (`Create security group` Fields)

| # | Exact AWS Console Field Name | Value to Put | Cost Impact | Mutability |
| :--- | :--- | :--- | :--- | :--- |
| **1** | `Security group name` | `voiceseek-vpce-sg` | `$0` | **No** (cannot rename SG name after creation!) |
| **2** | `Description` | `Allow HTTPS 443 from voiceseek-prod-vpc to Interface Endpoints` | `$0` | **No** (cannot edit description after creation!) |
| **3** | `VPC` | `vpc-0fcfda76ad0940eec (voiceseek-prod-vpc)` *(remove Default VPC first!)* | `$0` | **No** |
| **4** | `Inbound rules → Type` | `HTTPS` (`TCP 443`) | `$0` | Yes |
| **5** | `Inbound rules → Source` | `Custom` → `10.0.0.0/16` | `$0` | Yes |
| **6** | `Inbound rules → Description` | `HTTPS from voiceseek-prod-vpc` | `$0` | Yes |
| **7** | `Outbound rules` | Keep default (`All traffic → 0.0.0.0/0`) | `$0` | Yes |
| **8** | `Tags` | `Name = voiceseek-vpce-sg` | `$0` | Yes |

---

## Field-by-Field Deep Dive (With Production & Interview Details)

### Field 1: `Security group name`
* **Exact Field Name:** `Security group name`
* **Exact Value to Put:**
  ```text
  voiceseek-vpce-sg
  ```
* **Why We Put This Value:** Follows `<project>-<component>-sg`. Having one dedicated SG for all Interface Endpoints lets you manage PrivateLink firewall rules centrally without attaching your app SG or default SG.
* **Gotcha:** Unlike `Name` tags, the actual **`Security group name`** and **`Description`** are **immutable** in AWS—if you make a typo, you have to create a new SG.

---

### Field 2: `Description`
* **Exact Field Name:** `Description`
* **Exact Value to Put:**
  ```text
  Allow HTTPS 443 from voiceseek-prod-vpc to Interface Endpoints
  ```
* **Why We Put This Value:** AWS requires a non-empty description (max 255 chars, ASCII only) explaining the Security Group's exact purpose for security audits.

---

### Field 3: `VPC`
* **Exact Field Name:** `VPC`
* **Exact Value to Put:** `vpc-0fcfda76ad0940eec (voiceseek-prod-vpc)`
* **CRITICAL GOTCHA:** AWS often pre-selects the **Default VPC** (`vpc-0c080b001109cbbe6`) in this box! Click the **`×`** next to the Default VPC first and select **`vpc-0fcfda76ad0940eec (voiceseek-prod-vpc)`**. A Security Group can NEVER be moved to another VPC after creation!

---

### Field 4, 5 & 6: `Inbound rules` (`Add rule`)
* **Exact Field Names:** `Type`, `Source`, `Description - optional`
* **Exact Values to Put:**
  * Click **`Add rule`**:
  * **`Type`:** `HTTPS` *(automatically locks `Protocol = TCP`, `Port range = 443`)*
  * **`Source`:** `Custom` → type **`10.0.0.0/16`**
  * **`Description - optional`:** `HTTPS from voiceseek-prod-vpc`
* **Why We Put These Values:**
  * Every AWS PrivateLink Interface Endpoint (`secretsmanager`, `ssm`, `ssmmessages`, `ec2messages`, `logs`, `monitoring`) listens strictly on **HTTPS port `443`**.
  * Using `10.0.0.0/16` allows any EC2/ECS/EKS/Lambda inside `voiceseek-prod-vpc` to call PrivateLink APIs over HTTPS (and IAM policies + VPC Endpoint Policies still control who can actually read secrets or run SSM!).
  * **Enterprise Tightening Option:** In Step 2 (Security Groups), ultra-strict teams replace `10.0.0.0/16` with specific Security Group IDs (e.g., `voiceseek-backend-sg`, `voiceseek-dialer-sg`).

---

### Field 7: `Outbound rules`
* **Exact Value to Put:** Leave default (`All traffic`, `0.0.0.0/0`).
* **Why:** Security Groups are **stateful**—when EC2 sends a `443` request into the Interface Endpoint ENI, the return response is automatically allowed back out regardless of outbound rules. Interface Endpoints only accept inbound connections on `443`.

---

### Field 8: `Tags`
* **Exact Value to Put:** Click **`Add new tag`** → Key: `Name`, Value: `voiceseek-vpce-sg`.
* **Why:** AWS does **not** always auto-populate a `Name` tag from `Security group name`—adding `Name = voiceseek-vpce-sg` ensures the `Name` column in tables and dropdowns isn't blank!

---

## Verification & Immediate Next Step

1. Go to **VPC → Security → Security groups → Create security group**.
2. Remove the Default VPC (`×`) and select **`vpc-0fcfda76ad0940eec (voiceseek-prod-vpc)`**.
3. Fill in Name, Description, Inbound `HTTPS (443)` from `10.0.0.0/16`, and `Name = voiceseek-vpce-sg` tag.
4. Click **`Create security group`**.
5. **Next Mini-Step (1.3c):** We will create our **PrivateLink Interface Endpoints** (`secretsmanager`, `ssm`, `ssmmessages`, `ec2messages`, `logs`, `monitoring`) attaching `voiceseek-vpce-sg`!
