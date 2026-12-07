# Step 1 — Mini-Step 1.3a: Create S3 VPC Gateway Endpoint (`Create endpoint` Screen Deep Dive)

**AWS Console Path:** `VPC → PrivateLink and Lattice → Endpoints → Create endpoint` (`us-east-2` / Ohio)  
**Parent Runbook:** [voiceseek-ec2-complete-runbook.md](../voiceseek-ec2-complete-runbook.md) (`Step 1 — Sub-part 1.3`)  
**Purpose:** Provision a **$0.00 free S3 Gateway Endpoint** inside `voiceseek-prod-vpc` and attach it to `voiceseek-prod-private-app-rt` (`rtb-054d35aedbea1ca39`). All S3 traffic from your Private App EC2 instances (call recordings, CodeDeploy bundles, exports, OS repo mirrors hosted on S3) will route privately over AWS's internal backbone instead of going through the paid NAT Gateway (`$0.045/GB`).

---

## Where to Go in the AWS Console

1. **Left Sidebar (Fastest from your current screen):** Scroll to the bottom of the left VPC sidebar under **`PrivateLink and Lattice`** → click **`Endpoints`** → click the black **`Create endpoint`** button (top right).
2. **Top AWS Search Bar (`Alt+S`):** Type **`Endpoints`** → click **Endpoints** *(VPC)* → click **`Create endpoint`**.

---

## Quick Reference Table (`Create endpoint` Fields)

| # | Exact AWS Console Field Name | Value to Put | Cost Impact | Mutability |
| :--- | :--- | :--- | :--- | :--- |
| **1** | `Name tag - optional` | `voiceseek-prod-s3-endpoint` | `$0` | Yes |
| **2** | `Type` *(Service category)* | `AWS services` | `$0` | **No** |
| **3** | `Services` | `com.amazonaws.us-east-2.s3` (**Type = `Gateway`**!) | **`$0.00/hr` + `$0.00/GB`** | **No** |
| **4** | `VPC` | `vpc-0fcfda76ad0940eec (voiceseek-prod-vpc)` | `$0` | **No** |
| **5** | `Route tables` | Check **`rtb-054d35aedbea1ca39` (`voiceseek-prod-private-app-rt`)** | `$0` | Yes |
| **6** | `Policy` | `Full access` *(or `Custom` account-restricted policy in strict enterprises)* | `$0` | Yes |
| **7** | `Tags` *(optional extra)* | `Name` (auto) + `Environment = prod` | `$0` | Yes |

---

## Field-by-Field Deep Dive (With Production & Interview Details)

### Field 1: `Name tag - optional`
* **Exact Field Name:** `Name tag - optional`
* **Exact Value to Put:**
  ```text
  voiceseek-prod-s3-endpoint
  ```
* **Why We Put This Value:** Clearly identifies this as the S3 Gateway Endpoint inside `voiceseek-prod-vpc`.

---

### Field 2: `Type` (Service category) & `Service Region`
* **Exact Field Names:** `Type` and `Service Region` (`Enable Cross Region endpoint`)
* **Exact Values to Put:** **`AWS services`** and keep **`Enable Cross Region endpoint` Unchecked** *(connect to `us-east-2` S3 in the same region)*.
* **Why We Put This Value:** We are connecting directly to Amazon S3 in `us-east-2` (`$0.00`), rather than a partner/custom PrivateLink service (`Endpoint services`) or cross-region paid endpoint.

---

### Field 3: `Services` (`com.amazonaws.us-east-2.s3` — **Pick `Gateway`, NOT `Interface`!**)
* **Exact Field Name:** `Services`
* **Exact Value to Select:**
  * Type **`s3`** in the Services search box and press **Enter**.
  * Look closely at the **`Type`** column — AWS lists **TWO** S3 endpoints:
    1. **`com.amazonaws.us-east-2.s3` | Type: `Gateway`** ✅ **CHOOSE THIS ONE (`$0.00`)!**
    2. `com.amazonaws.us-east-2.s3` | Type: `Interface` ❌ *(Costs `~$0.01/hr` per AZ = `~$22/mo` + `$0.01/GB` — only needed if on-prem VPN/Direct Connect servers outside AWS must reach S3 privately!)*
* **Everything You Need to Know About Gateway vs. Interface Endpoints (Guaranteed Interview Question!):**
  * **Only TWO AWS services have free `Gateway` Endpoints:** **Amazon S3** and **Amazon DynamoDB**.
  * **How a Gateway Endpoint works:** It does NOT create ENIs or use private IPs in your subnets! Instead, AWS injects a **Prefix List (`pl-xxx → vpce-xxx`)** into your chosen Route Table(s). Because a Prefix List is more specific than `0.0.0.0/0 → nat-xxx`, S3 traffic automatically bypasses your NAT Gateway and travels straight to S3 inside AWS!
  * **How an Interface Endpoint (AWS PrivateLink) works:** Creates elastic network interfaces (ENIs) with private IPs inside your subnets and charges `~$0.01/hr` per AZ (~$7.30/mo per AZ) + `$0.01/GB`. Used for `ssm`, `secretsmanager`, `logs`, `ecr.api`, `ecr.dkr`, etc.

---

### Field 4: `VPC` & `Additional settings` (`IP address type` / `DNS record IP type`)
* **Exact Field Names:** `VPC`, `IP address type`, `DNS record IP type`
* **Exact Values to Put:**
  * `VPC`: `vpc-0fcfda76ad0940eec (voiceseek-prod-vpc)`
  * `IP address type`: **`IPv4`** *(our VPC is IPv4-only)*
  * `DNS record IP type`: **`Service defined`** *(default)*
* **Why We Put This Value:** Links the S3 Gateway Endpoint to our production IPv4 VPC so its route tables appear in the list below.

---

### Field 5: `Route tables`
* **Exact Field Name:** `Route tables`
* **Exact Value to Check:**
  * Check **`rtb-054d35aedbea1ca39` (`voiceseek-prod-private-app-rt`)** ✅
  * *(Do **NOT** check `voiceseek-prod-data-rt` — keep data subnets strictly local-only; and `public-rt` isn't needed unless public instances existed.)*
* **What Happens Automatically When You Save:**
  * AWS automatically adds a managed route inside `voiceseek-prod-private-app-rt`:
    * `Destination`: `pl-7ba54012` (all S3 public IP ranges in `us-east-2`)
    * `Target`: `vpce-xxxxxxxx` (`voiceseek-prod-s3-endpoint`)
  * You cannot manually edit or delete this prefix-list route from the Route Table—it is controlled by this Endpoint association!

---

### Field 6: `Policy`
* **Exact Field Name:** `Policy`
* **Exact Value to Put:** **`Full access`** *(for lab / standard setups)*
* **Everything You Need to Know About VPC Endpoint Policies (Security Bonus!):**
  * **`Full access`** means the *endpoint itself* doesn't block S3 requests—your **EC2 IAM Instance Profile** still controls exactly which buckets and actions an EC2 server is allowed to call.
  * **Enterprise Data-Exfiltration Defense (`Custom` Policy):** Even if a compromised EC2 has an attacker's IAM keys, a **Custom VPC Endpoint Policy** can enforce `aws:ResourceAccount = 043699392309` (plus AWS OS repo buckets), making it impossible for servers in your VPC to upload data to an external attacker's S3 bucket!

---

### Field 7: `Tags` *(Optional — Best Practice)*
* **Exact Field Name:** `Tags`
* **Exact Value to Put:** Keep auto-generated `Name = voiceseek-prod-s3-endpoint`.

---

## Verification & Immediate Next Step

1. Go to **VPC → Endpoints** (left sidebar bottom under `PrivateLink and Lattice`) → click **`Create endpoint`**.
2. Fill in Fields `1`–`6` (double-check **Type = `Gateway`** on `com.amazonaws.us-east-2.s3`!).
3. Click **`Create endpoint`**.
4. Verify Status = **`Available`**, and check **`voiceseek-prod-private-app-rt` → Routes** to see the new `pl-... → vpce-...` S3 route added automatically!
5. **Next Mini-Step (1.3b):** We'll discuss **PrivateLink Interface Endpoints (`ssm`, `secretsmanager`, `logs`) vs. NAT Gateway** (production security vs. lab cost) and **VPC Flow Logs (`1.4`)** to wrap up Step 1!
