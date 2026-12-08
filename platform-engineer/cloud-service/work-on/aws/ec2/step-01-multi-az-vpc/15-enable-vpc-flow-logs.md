# Step 1 — Mini-Step 1.4b: Enable VPC Flow Logs (`Create flow log` Screen Deep Dive)

**AWS Console Path:** `Alt+S → VPC → Your VPCs → vpc-0fcfda76ad0940eec (voiceseek-prod-vpc) → Flow logs tab → Create flow log` (`us-east-2` / Ohio)  
**Parent Runbook:** [voiceseek-ec2-complete-runbook.md](../voiceseek-ec2-complete-runbook.md) (`Step 1 — Sub-part 1.4`)  
**Prerequisite:** S3 bucket `voiceseek-prod-vpc-flow-logs-043699392309` created in [14-create-flow-logs-s3-bucket.md](./14-create-flow-logs-s3-bucket.md).  
**Purpose:** Capture network IP traffic metadata (`ACCEPT` & `REJECT`) across every Elastic Network Interface (ENI) inside `voiceseek-prod-vpc` into partitioned **Parquet** files on Amazon S3 for security forensics, compliance auditing, and debugging blocked connections.

---

## Where to Go in the AWS Console

1. **Top AWS Search Bar (`Alt+S`):** Type **`VPC`** → click **VPC**.
2. **Left Sidebar:** Under **`Virtual private cloud`**, click **`Your VPCs`**.
3. Click **`vpc-0fcfda76ad0940eec`** (`voiceseek-prod-vpc`) to open its details panel.
4. Click the **`Flow logs`** tab (middle tab row, next to `CIDRs`) → click **`Create flow log`** (right side).

---

## Quick Reference Table (`Create flow log` Fields)

| # | Exact AWS Console Field Name | Value to Put | Cost Impact | Mutability |
| :--- | :--- | :--- | :--- | :--- |
| **1** | `Name - optional` | `voiceseek-prod-vpc-flow-logs` | `$0` | Yes |
| **2** | `Filter` | `All` | `$0.25/GB` S3 delivery (free tier/low volume) | **No** |
| **3** | `Maximum aggregation interval` | `1 minute` | `$0` | **No** |
| **4** | `Destination` | `Send to an Amazon S3 bucket` | `~22×` cheaper than CloudWatch Logs | **No** |
| **5** | `S3 bucket ARN` | `arn:aws:s3:::voiceseek-prod-vpc-flow-logs-043699392309` | `$0.023/GB/mo` S3 storage | **No** |
| **6** | `Log record format` | `AWS default format` | `$0` | **No** |
| **7** | `Log file format` | `Parquet` | Cuts Athena scan cost/size ~70% | **No** |
| **8** | `Hive-compatible S3 prefix` | **Checked (`Enable`)** | `$0` | **No** |
| **9** | `Partition logs by time` | `Every 1 hour (60 minutes)` | `$0` | **No** |
| **10** | `Tags` | `Name = voiceseek-prod-vpc-flow-logs` | `$0` | Yes |

---

## Field-by-Field Deep Dive (With Production & Interview Details)

### Field 1: `Name - optional`
* **Exact Field Name:** `Name - optional`
* **Exact Value to Put:**
  ```text
  voiceseek-prod-vpc-flow-logs
  ```
* **Why:** Gives this flow log subscription a clear `Name` tag inside the VPC's **Flow logs** list.

---

### Field 2: `Filter`
* **Exact Field Name:** `Filter`
* **Exact Value to Put:** **`All`**
* **Why We Put This Value:**
  * **`All`** logs **both** `ACCEPT` and `REJECT` traffic:
    * **`REJECT` logs:** Immediately expose port scans, brute-force attempts, and **accidental Security Group / NACL misconfigurations** (e.g., `"Why can't NestJS connect to RDS on 5432?"` → search `REJECT` for `5432`!).
    * **`ACCEPT` logs:** Prove which services talked to whom (compliance), measure **cross-AZ data transfer costs**, and show how much traffic hit your NAT Gateway vs. S3 Gateway Endpoint!
* **Options Explained:** `Accept` (only allowed traffic), `Reject` (only blocked traffic—cheaper if you only care about security blocks), `All` (full production visibility).

---

### Field 3: `Maximum aggregation interval`
* **Exact Field Name:** `Maximum aggregation interval`
* **Exact Value to Put:** **`1 minute`**
* **Why We Put This Value:**
  * Controls how often AWS batches flow records and writes them out (`1 minute` vs `10 minutes`).
  * During a production outage (`"DB connection just started timing out!"`), waiting **10 minutes** just to see if a Security Group or NACL blocked the packet is painful. **`1 minute`** gives near-real-time troubleshooting at no extra per-minute fee.

---

### Field 4: `Destination`
* **Exact Field Name:** `Destination`
* **Exact Value to Put:** **`Send to an Amazon S3 bucket`**
* **Everything You Need to Know About Destination Choices:**
  1. **`Amazon S3` (Standard Production Archive & Athena Analytics):** Costs `$0.25/GB` delivery + `$0.023/GB/mo` storage (`~22×` cheaper than CloudWatch Logs), and pairs directly with **Amazon Athena** SQL queries.
  2. **`CloudWatch Logs` (Real-Time Alerts):** Costs `$0.50/GB` ingestion + `$0.03/GB/mo` storage—only used when you need immediate CloudWatch Metric Filters / real-time alarms on `REJECT` spikes.
  3. **`Amazon Data Firehose`:** Streams flow logs directly into Splunk, Datadog, or OpenSearch SIEMs in enterprise SOCs.

---

### Field 5: `S3 bucket ARN`
* **Exact Field Name:** `S3 bucket ARN`
* **Exact Value to Put:**
  ```text
  arn:aws:s3:::voiceseek-prod-vpc-flow-logs-043699392309
  ```
* **What AWS Does Automatically:** When you specify an S3 bucket in your own account, AWS automatically attaches a **Bucket Policy** to `voiceseek-prod-vpc-flow-logs-043699392309` granting `delivery.logs.amazonaws.com` permission to write log files (`s3:PutObject`).

---

### Field 6: `Log record format`
* **Exact Field Name:** `Log record format`
* **Exact Value to Put:** **`AWS default format`**
* **What Fields Are Recorded:** `version account-id interface-id srcaddr dstaddr srcport dstport protocol packets bytes start end action log-status`.
* **When Enterprises Choose `Custom format`:** Security teams add extra v3/v5 fields like `pkt-srcaddr`, `pkt-dstaddr` (shows original IP before NAT!), `flow-direction` (`ingress` vs `egress`), `tcp-flags`, and `az-id` to debug NAT and cross-AZ costs even faster.
* **Privacy Note (Interview Question!):** VPC Flow Logs capture **only IP header metadata** (IPs, ports, bytes, `ACCEPT`/`REJECT`)—they **never** capture packet contents/payloads!

---

### Field 7, 8 & 9: `Log file format`, `Hive-compatible S3 prefix`, `Partition logs by time`
* **Exact Values to Put:**
  * `Log file format`: **`Parquet`** (compressed columnar binary format—`~70%` smaller storage and `~5–10×` faster/cheaper **Athena** SQL scans than plain text!)
  * `Hive-compatible S3 prefix`: **Checked** (formats folders as `.../year=2026/month=12/day=08/hour=15/` so Athena & Spark auto-discover partitions cleanly!)
  * `Partition logs by time`: **`Every 1 hour (60 minutes)`** (prevents Athena from scanning an entire 24-hour file when debugging a 15-minute incident).

---

### Field 10: `Tags`
* **Exact Value to Put:** `Name = voiceseek-prod-vpc-flow-logs` (auto-populated from Name field).

---

## Verification & Immediate Next Step (Completing Step 1!)

1. Click **`Create flow log`**.
2. Wait ~30 seconds and verify in `voiceseek-prod-vpc → Flow logs` tab that **Status** = **`Active`**.
3. *(Note: After 5–10 minutes of VPC activity, AWS will create the first `AWSLogs/043699392309/vpcflowlogs/...` Parquet files inside `voiceseek-prod-vpc-flow-logs-043699392309`.)*
4. **Step 1 Complete!** Next we move to **Step 2: Chained Zero-Trust Security Groups, NACLs & AWS WAFv2**!
