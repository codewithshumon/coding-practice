# Step 1 — Mini-Step 1.3c: Create PrivateLink Interface Endpoints (`Create endpoint` Screen Deep Dive)

**AWS Console Path:** `VPC → PrivateLink and Lattice → Endpoints → Create endpoint` (`us-east-2` / Ohio)  
**Parent Runbook:** [voiceseek-ec2-complete-runbook.md](../voiceseek-ec2-complete-runbook.md) (`Step 1 — Sub-part 1.3`)  
**Prerequisite:** `voiceseek-vpce-sg` Security Group created in [12-vpce-security-group.md](./12-vpce-security-group.md).  
**Purpose:** Create the 6 production **PrivateLink Interface Endpoints** (`ssm`, `ssmmessages`, `ec2messages`, `secretsmanager`, `logs`, `monitoring`) inside our **Private App Subnets** so all AWS management, secrets, and observability traffic stays 100% on AWS's private backbone.

---

## Where to Go in the AWS Console

1. **Left Sidebar:** Under **`PrivateLink and Lattice`** → click **`Endpoints`** → click **`Create endpoint`**.
2. **Top Search (`Alt+S`):** Type **`Endpoints`** → click **Endpoints** *(VPC)* → click **`Create endpoint`**.

---

## Quick Reference Table (`Interface` Endpoint Fields)

> **Cost & AZ Selection Note (Read Before Choosing Subnets):**
> * Each Interface Endpoint charges **`$0.01/hr` per AZ** (`~$7.30/mo` per AZ).
> * **Full 3-AZ Production:** Select all 3 Private App Subnets (`private-app-2a`, `2b`, `2c`) = `~$21.90/mo` per endpoint (`6 × $21.90 ≈ $131/mo`).
> * **2-AZ HA or 1-AZ Practice (Still Full PrivateLink Functionality!):** Selecting **2 AZs** (`2a`, `2b`) costs `~$14.60/mo` per endpoint, or **1 AZ** (`2a`) costs `~$7.30/mo` per endpoint (`6 × $7.30 ≈ $44/mo`) while you practice—and remember to **delete all Interface Endpoints during final teardown**!

| # | Exact AWS Console Field Name | Value to Put | Cost Impact | Mutability |
| :--- | :--- | :--- | :--- | :--- |
| **1** | `Name tag - optional` | `voiceseek-prod-<service>-vpce` *(see list below)* | `$0` | Yes |
| **2** | `Type` | `AWS services` | `$0` | **No** |
| **3** | `Services` | `com.amazonaws.us-east-2.<service>` (**Type = `Interface`**) | `$0.01/hr` per AZ + `$0.01/GB` | **No** |
| **4** | `VPC` | `vpc-0fcfda76ad0940eec (voiceseek-prod-vpc)` | `$0` | **No** |
| **5** | `Additional settings → Enable private DNS name` | **Checked** (`Private DNS` = Enabled) | `$0` | Yes |
| **6** | `Subnets` (`Availability Zone` + `Subnet ID`) | Check AZs (`2a`, `2b`, `2c` or `2a`+`2b`) & pick **`voiceseek-prod-private-app-*`** | Determines hourly cost | Yes |
| **7** | `Designate IP addresses` / `IP address type` | Leave `Designate IP addresses` **Unchecked** (`Auto-assign`) & `IPv4` | `$0` | **No** |
| **8** | `Security groups` | Check **`voiceseek-vpce-sg`** (`sg-0d06c7efc32cf6510`) *(uncheck default SG!)* | `$0` | Yes |
| **9** | `Policy` | `Full access` *(or restricted custom policy)* | `$0` | Yes |
| **10** | `Tags` | `Name = voiceseek-prod-<service>-vpce` | `$0` | Yes |

### The 6 Production Interface Endpoints to Create (Repeat Same Form 6 Times)
| Order | Endpoint Name Tag | Exact Service Name (`us-east-2`) | Why Production Needs It |
| :--- | :--- | :--- | :--- |
| **1** | `voiceseek-prod-secretsmanager-vpce` | `com.amazonaws.us-east-2.secretsmanager` | Fetch RDS, JWT & Telephony secrets privately at boot |
| **2** | `voiceseek-prod-ssm-vpce` | `com.amazonaws.us-east-2.ssm` | Core Systems Manager API (Parameter Store, Run Command, Patch) |
| **3** | `voiceseek-prod-ssmmessages-vpce` | `com.amazonaws.us-east-2.ssmmessages` | **SSM Session Manager** interactive shell (replaces SSH port `22`) |
| **4** | `voiceseek-prod-ec2messages-vpce` | `com.amazonaws.us-east-2.ec2messages` | SSM Agent message bus for Run Command & Patch Manager |
| **5** | `voiceseek-prod-logs-vpce` | `com.amazonaws.us-east-2.logs` | CloudWatch Agent ships app/`journald` logs privately (`$0.01/GB` vs NAT `$0.045/GB`) |
| **6** | `voiceseek-prod-monitoring-vpce` | `com.amazonaws.us-east-2.monitoring` | CloudWatch Agent ships memory/disk/procstat metrics privately |

---

## Field-by-Field Deep Dive (With Production & Interview Details)

### Field 1 – 4: `Name tag`, `Type`, `Services`, `VPC`
* **Why `Interface` instead of `Gateway`?** Only S3 and DynamoDB have free Gateway Endpoints. All other AWS APIs drop private **ENIs** inside your subnets via AWS PrivateLink (`Type = Interface`).

### Field 5: `Additional settings → Enable private DNS name` (`Private DNS`)
* **Exact Value:** **Checked** (`Enabled`) + `DNS record IP type = IPv4`.
* **Why:** Creates an invisible VPC Route 53 private DNS mapping so `secretsmanager.us-east-2.amazonaws.com` (and `ssm...`, `logs...`) automatically resolves to your private ENI IP (`10.0.x.x`) instead of a public AWS IP.
* **Requirement:** Works **only** because we enabled `Enable DNS resolution` and `Enable DNS hostnames` in Mini-Step `1.1b`!

### Field 6 & 7: `Subnets` (Private App Subnets) & `Designate IP addresses`
* **Exact Values:** Check the Availability Zone checkboxes (`use2-az1 (us-east-2a)`, `use2-az2 (us-east-2b)`, `use2-az3 (us-east-2c)`) and in each **`Subnet ID`** dropdown select **`voiceseek-prod-private-app-2a`**, **`2b`**, **`2c`** (never Public Subnets or Data Subnets!). Leave **`Designate IP addresses`** unchecked so AWS auto-assigns private IPs from your `/19` subnets.
* **Why:** AWS places 1 ENI per selected AZ. Even if you only select `2a` + `2b` (`2` AZs) to save money, instances in `2c` can still reach those ENIs over local VPC routing (`10.0.0.0/16 → local`). For maximum zero-cross-AZ latency & HA in production, select all `3` Private App Subnets.

### Field 8: `Security groups`
* **Exact Value:** Check **`voiceseek-vpce-sg`** and **uncheck** the VPC `default` Security Group!
* **Why:** Allows `TCP 443` from `10.0.0.0/16` into the PrivateLink ENIs. If you forget to attach `voiceseek-vpce-sg` and leave the `default` SG (which only allows self-referenced traffic), **every AWS CLI/SDK call and SSM Session Manager session will hang and time out!**

### Field 9: `Policy`
* **Exact Value:** `Full access` (IAM roles on EC2 still enforce least privilege).

---

## Teardown Reminder (For Later Cleanup)
* All created `vpce-...` Interface Endpoints incur hourly charges while active. When tearing down the lab later, delete **all 6 Interface Endpoints** under **VPC → Endpoints → Actions → Delete VPC endpoints** (this also removes their auto-created ENIs cleanly).

---

## Verification & Immediate Next Step
1. Create the 6 Interface Endpoints above and wait until all show **`Status = Available`**.
2. **Next Mini-Step (1.4):** Enable **VPC Flow Logs** on `voiceseek-prod-vpc` to complete **Step 1**!
