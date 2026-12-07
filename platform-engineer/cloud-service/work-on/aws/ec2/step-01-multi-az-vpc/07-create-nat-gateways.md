# Step 1 — Mini-Step 1.2b: Create NAT Gateway (`Create NAT gateway` Screen Deep Dive)

**AWS Console Path:** `VPC → Virtual private cloud → NAT gateways → Create NAT gateway` (`us-east-2` / Ohio)  
**Parent Runbook:** [voiceseek-ec2-complete-runbook.md](../voiceseek-ec2-complete-runbook.md) (`Step 1 — Sub-part 1.2`)  
**Purpose:** Provision a managed **NAT Gateway** inside a **Public Subnet** so EC2 instances in our **Private App Subnets** (which have **no public IPs**) can initiate outbound connections to the internet (Twilio, Telnyx, OpenAI, OS updates) while blocking all unsolicited inbound internet connections.

---

## Where to Go in the AWS Console

1. **Left Sidebar (Fastest from your current screen):** Under **`Virtual private cloud`** (below `Elastic IPs` and `Managed prefix lists`), click **`NAT gateways`** → click the black **`Create NAT gateway`** button (top right).
2. **Top AWS Search Bar (`Alt+S`):** Type **`NAT gateways`** → click **NAT gateways** *(VPC feature)* → click **`Create NAT gateway`**.

---

## Quick Reference Table (`Create NAT gateway` Fields)

> **Cost & Architecture Choice (`1` vs `3` NAT Gateways):**
> * **Full Enterprise Production:** Create **3 NAT Gateways** (1 in `public-2a`, 1 in `public-2b`, 1 in `public-2c`) so Private App Subnets in each AZ route strictly to their *same-AZ* NAT Gateway (zero cross-AZ fees, zero single-AZ failure). Cost: `3 × $0.045/hr ≈ $98.55/mo` + `$0.045/GB`.
> * **Budget / Lab Practice (Recommended Today):** Create **1 NAT Gateway** in `voiceseek-prod-public-2a` (`$0.045/hr ≈ $32.85/mo`, and delete it when pausing your lab!). All 3 Private App Subnets can share it temporarily.

| # | Exact AWS Console Field Name | Value to Put (1 NAT Lab / AZ-2a) | Production 3-AZ Values | Cost Impact | Mutability |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **1** | `Name - optional` | `voiceseek-prod-nat-2a` | `...-nat-2a`, `2b`, `2c` | `$0` | Yes |
| **2** | `Availability mode` | `Zonal` | `Zonal` *(or `Regional`)* | Same (`$0.045/hr` per active AZ) | **No** |
| **3** | `Subnet` | `voiceseek-prod-public-2a` | `public-2a`, `public-2b`, `public-2c` | `$0` | **No** |
| **4** | `Connectivity type` | `Public` | `Public` | `$0.045/hr` + `$0.045/GB` | **No** |
| **5** | `Elastic IP allocation ID` | Click **`Allocate Elastic IP`** | 1 new EIP per NAT GW | `$0/hr` while attached | **No** |
| **6** | `Tags` *(optional extra)* | `Name` (auto) + `Environment = prod` | Same | `$0` | Yes |

---

## Field-by-Field Deep Dive (With Production & Interview Details)

### Field 1: `Name - optional`
* **Exact Field Name:** `Name - optional`
* **Exact Value to Put:**
  ```text
  voiceseek-prod-nat-2a
  ```
  *(If building full 3-AZ production, repeat for `voiceseek-prod-nat-2b` and `voiceseek-prod-nat-2c`.)*
* **Why We Put This Value:**
  * Including the AZ suffix (`-2a`) makes it immediately obvious which AZ's Private Route Table should point to this NAT Gateway (`private-app-rt-2a → voiceseek-prod-nat-2a`).

---

### Field 2: `Availability mode`
* **Exact Field Name:** `Availability mode`
* **Exact Value to Put:** **`Zonal`**
* **Why We Put This Value:**
  * `Zonal` binds this NAT Gateway strictly to one specific Public Subnet (`voiceseek-prod-public-2a`), giving us exact control over subnet placement, Elastic IP whitelisting, and predictable **1-AZ cost (`$0.045/hr`)** during our lab.
* **Everything You Need to Know About `Zonal` vs. `Regional - new`:**
  * **`Zonal` (Traditional / Granular Control):** You deploy 1 NAT Gateway per AZ (`nat-2a`, `nat-2b`, `nat-2c`) and create 1 Private Route Table per AZ pointing to its local NAT Gateway. Gives strict AZ isolation and deterministic per-AZ routing.
  * **`Regional - new` (AWS Regional NAT Gateway):** Automatically scales and manages NAT capacity across multiple AZs in your VPC behind a single NAT Gateway resource (simplifying multi-AZ route tables so all Private Subnets can point to one NAT GW ID, while AWS charges per AZ where capacity is active).
  * **Immutable:** You cannot convert a `Zonal` NAT Gateway to `Regional` after creation.

---

### Field 3: `Subnet`
* **Exact Field Name:** `Subnet`
* **Exact Value to Put:** **`voiceseek-prod-public-2a`** (`subnet-0a47e53997ce3affb`)
* **Why We Put This Value (TOP INTERVIEW TRICK QUESTION!):**
  * Beginners often accidentally put a NAT Gateway inside a *Private* subnet because it serves private EC2 instances. **That breaks completely!**
  * A **Public NAT Gateway MUST live inside a Public Subnet** (a subnet whose Route Table points `0.0.0.0/0 → voiceseek-prod-igw`) so it can send translated traffic out to the Internet Gateway and receive the return packets!
* **Everything You Need to Know About This Field:**
  * **NAT Gateway is Zonal (Single-AZ):** Unlike an Internet Gateway (which is regional/redundant), **1 NAT Gateway lives inside 1 Availability Zone**.
  * **Cross-AZ Cost & Blast Radius:** If you run only 1 NAT Gateway in `2a` and private EC2 instances in `2b` and `2c` use it, you pay **`$0.01/GB` cross-AZ data transfer** AND if `us-east-2a` goes down, `2b` and `2c` lose outbound internet! That is why production architectures put **1 NAT Gateway in each AZ**.
  * **Bandwidth & Scalability:** AWS NAT Gateway automatically scales from **5 Gbps up to 100 Gbps** burst and supports up to **55,000 simultaneous connections per destination IP:port** (you can attach up to 8 secondary EIPs if you ever hit port exhaustion!).

---

### Field 4: `Connectivity type`
* **Exact Field Name:** `Connectivity type`
* **Exact Value to Put:** **`Public`**
* **Why We Put This Value:**
  * Our private EC2 instances (Next.js, NestJS, Go Dialer) need outbound access to **public internet APIs** (Twilio, Telnyx, OpenAI, Stripe, Ubuntu/AL2023 package repos).
  * `Public` connectivity gives the NAT Gateway a public Elastic IP and routes outbound traffic via `voiceseek-prod-igw`.
* **Everything You Need to Know About `Public` vs `Private`:**
  * **`Public` (99% of SaaS use cases):** Translates private `10.0.x.x` IPs to a public Elastic IP for internet access (outbound-only; blocks inbound connections initiated from the internet).
  * **`Private` (Enterprise overlapping-IP use case):** Requires **no Elastic IP** and **no IGW**. Used when connecting two corporate VPCs or on-prem networks (over Transit Gateway / VPN / Direct Connect) that accidentally have **overlapping CIDRs** (e.g., both use `10.0.0.0/16`)—the Private NAT translates source IPs to a non-overlapping range!
  * **Immutable:** Cannot be switched between `Public` and `Private` after creation.

---

### Field 5: `Elastic IP allocation ID`
* **Exact Field Name:** `Elastic IP allocation ID`
* **Exact Value to Put:** Click the **`Allocate Elastic IP`** button right next to the dropdown (it auto-allocates a fresh static public IPv4 address and selects it).
* **Why We Put This Value:**
  * Every `Public` NAT Gateway needs a **static public IPv4 address (Elastic IP)** as the source IP seen by external servers.
  * **Real-World Telephony Benefit (VoiceSeek!):** External partners like **Twilio, Telnyx, Stripe, or enterprise SIP trunks** often let you **IP-allowlist** your server's outbound IP. Because all outbound requests from your entire Private App fleet exit through this Elastic IP (even across 50 auto-scaling EC2 instances!), you only have to give partners 1–3 static Elastic IPs!
* **Everything You Need to Know About Elastic IP Costs & Cleanup (GOTCHA!):**
  * **While attached to a running NAT Gateway:** Elastic IP is **$0.00/hr** (you only pay the NAT Gateway's `$0.045/hr` fee; **NAT Gateway's `$0.045/hr` hourly rate already includes its attached Elastic IPv4**).
  * **CRITICAL TEARDOWN GOTCHA:** When you later **delete** a NAT Gateway, AWS does **NOT** release the Elastic IP automatically! An **unattached (idle) Elastic IP costs `$0.005/hr` (`~$3.65/mo`)**. Always go to **VPC → Elastic IPs → Actions → Release Elastic IP addresses** right after deleting a NAT Gateway!

---

### Field 6: `Tags` *(Optional — Best Practice)*
* **Exact Field Name:** `Tags`
* **Exact Value to Put:** Keep auto-generated `Name = voiceseek-prod-nat-2a`, optionally add `Environment = prod` / `AZ = us-east-2a`.

---

## Verification & Immediate Next Step

1. Click **`Create NAT gateway`**.
2. Wait ~1–2 minutes and refresh until **State** changes from **`Pending`** to **`Available`**.
3. **Next Mini-Step (1.2c):** We will create and wire our **3-tier Route Tables** (`Public RT → IGW`, `Private App RT → NAT GW`, and verify `Isolated Data RT → local only`) so traffic actually flows!
