# Step 1 — Mini-Step 1.1b: Enable VPC DNS Settings (`Edit VPC settings` Screen Deep Dive)

**AWS Console Path:** `VPC → Your VPCs → select voiceseek-prod-vpc (vpc-0fcfda76ad0940eec) → Actions → Edit VPC settings`  
**Parent Runbook:** [voiceseek-ec2-complete-runbook.md](../voiceseek-ec2-complete-runbook.md) (`Step 1 — Sub-part 1.1`)  
**Purpose:** Enable private & public DNS hostname resolution inside `voiceseek-prod-vpc` so RDS, ElastiCache, ALB, PrivateLink Interface Endpoints, and Route 53 Private Hosted Zones work properly.

---

## Quick Reference Table (`Edit VPC settings` Fields)

| # | Exact AWS Console Field Name | Value to Select / Check | Cost Impact | Can Be Changed Later? |
| :--- | :--- | :--- | :--- | :--- |
| **1** | `Name tag` | Keep `voiceseek-prod-vpc` | `$0` | Yes (anytime) |
| **2** | `DHCP option set` | Keep default (`dopt-0934036a9221fe764`) | `$0` | Yes (anytime) |
| **3** | `Enable DNS resolution` | **Checked (Enabled)** *(default)* | `$0` | Yes (anytime) |
| **4** | `Enable DNS hostnames` | **Checked (Enabled)** *(MUST turn ON!)* | `$0` | Yes (anytime) |
| **5** | `Enable Network Address Usage metrics` | **Unchecked** *(keep OFF unless monitoring massive multi-team VPC scale)* | `$0` | Yes (anytime) |

---

## Field-by-Field Deep Dive (With Production & Interview Details)

### Field 1: `Name tag`
* **Exact Field Name:** `Name tag`
* **Exact Value to Put:** `voiceseek-prod-vpc` (already filled from Mini-Step 1.1a)
* **Why We Keep This Value:** Maintains consistent identification across all VPC views and downstream subnet/route-table creation screens.

---

### Field 2: `DHCP option set`
* **Exact Field Name:** `DHCP option set`
* **Exact Value to Put:** Keep the default (`dopt-0934036a9221fe764`)
* **Why We Keep This Value:**
  * The default AWS DHCP Option Set automatically gives every EC2 instance `domain-name = us-east-2.compute.internal` and `domain-name-servers = AmazonProvidedDNS` (which points to the Route 53 Resolver at `10.0.0.2`).
* **Everything You Need to Know About This Field:**
  * **When enterprises customize DHCP Option Sets:** When companies join EC2 instances to a corporate Active Directory domain (`corp.company.internal`), override NTP servers, or route DNS queries to custom on-prem/Bind DNS servers instead of `AmazonProvidedDNS`.
  * **Gotcha:** DHCP Option Sets are immutable—to change settings, you create a new DHCP Option Set and attach it here. Existing running EC2 instances pick up the change when their DHCP lease renews (or on reboot).

---

### Field 3: `Enable DNS resolution` (`enableDnsSupport`)
* **Exact Field Name:** `Enable DNS resolution`
* **Exact Value to Put:** **Checked (`Enabled`)** *(enabled by default)*
* **Why We Put This Value:**
  * Tells AWS to run the **Amazon Route 53 Resolver (`VPC_CIDR + 2`, i.e., `10.0.0.2`)** inside your VPC so instances can resolve external domains (like `api.twilio.com`, `api.openai.com`, `deb.debian.org`) and AWS service endpoints (`secretsmanager.us-east-2.amazonaws.com`).
* **Everything You Need to Know About This Field:**
  * **What happens if OFF:** Every DNS lookup inside EC2 (`nslookup`, `curl`, `apt update`, `aws secretsmanager`) times out because the Amazon-provided DNS server at `10.0.0.2` (and `169.254.169.253`) stops responding!
  * **Terraform equivalent:** `enable_dns_support = true`.
  * **When would anyone turn it OFF?** Only if an enterprise runs its own custom DNS servers (e.g., Bind/Active Directory DNS via custom DHCP Options Set) and deliberately disables AWS's resolver.
  * **Prerequisite for `Enable DNS hostnames`:** You cannot use AWS private DNS hostnames or Route 53 Private Hosted Zones unless `Enable DNS resolution` is `true`.

---

### Field 4: `Enable DNS hostnames` (`enableDnsHostnames`)
* **Exact Field Name:** `Enable DNS hostnames`
* **Exact Value to Put:** **Checked (`Enabled`)** *(**OFF by default** when using `VPC only`!)*
* **Why We Put This Value:**
  * By default, AWS turns this **OFF** on manually created VPCs.
  * When enabled, EC2 instances with public IPs receive public DNS hostnames (`ec2-x-x-x-x.us-east-2.compute.amazonaws.com`), **and more importantly in our private-subnet architecture**, AWS services inside your VPC can use **private DNS names**:
    1. **VPC Interface Endpoints (PrivateLink):** Required for **Private DNS names** on `ssm`, `secretsmanager`, `logs`, `ecr.api` — without `Enable DNS hostnames = Enabled`, your EC2 instances cannot automatically resolve `secretsmanager.us-east-2.amazonaws.com` to the private VPC Endpoint IP!
    2. **RDS & ElastiCache:** Required for resolving private database/cache endpoints cleanly and for Route 53 Private Hosted Zones.
    3. **SSM Session Manager & EKS/ALB integrations:** Many AWS SDKs and agents rely on private VPC DNS resolution.
* **Everything You Need to Know About This Field:**
  * **CRITICAL GOTCHA (Top Real-World Mistake):** In Terraform (`resource "aws_vpc"`), `enable_dns_hostnames` defaults to **`false`**! If you forget `enable_dns_hostnames = true` in Terraform or `VPC only` console creation, **PrivateLink Interface Endpoints (`private_dns_enabled = true`) will fail to create with `InvalidParameter: enableDnsHostnames must be enabled`**, and **EKS worker nodes will fail to join the cluster**!
  * **Terraform equivalent:** `enable_dns_hostnames = true`.
  * **Cost:** **$0.00**.

---

### Field 5: `Enable Network Address Usage metrics`
* **Exact Field Name:** `Enable Network Address Usage metrics`
* **Exact Value to Put:** **Unchecked** *(default)*
* **Why We Put This Value:**
  * Tracks **Network Address Usage (NAU)** limits in CloudWatch (every ENI, IPv4/IPv6 address, NAT GW, etc. counts toward a VPC's default `64,000` NAU quota).
  * For a single VPC with dozens of instances/subnets, you are nowhere near the `64,000` NAU limit, so keeping it off avoids extra CloudWatch custom-metric noise.
* **Everything You Need to Know About This Field:**
  * **When large enterprises enable it:** Massive hub/shared VPCs (e.g., large EKS clusters or multi-team shared VPCs) where exhausting the `64,000` NAU quota (hard limit `256,000`) would suddenly block launching new EC2 instances or Pods!
  * **Note:** Enabling NAU metrics sends a metric (`NetworkAddressUsage`) to CloudWatch for monitoring/alarms against quota exhaustion.

---

## Verification & Immediate Next Step

1. Click **Save** at the bottom right of **Edit VPC settings**.
2. Verify in the `voiceseek-prod-vpc` **Details** tab below the table that both:
   * `DNS resolution` = **`Enabled`**
   * `DNS hostnames` = **`Enabled`**
3. **Next Mini-Step (1.1c):** We will go to **VPC → Subnets → Create subnet** and create our first tier of subnets (**Public Subnets** across `us-east-2a`, `2b`, `2c`).
