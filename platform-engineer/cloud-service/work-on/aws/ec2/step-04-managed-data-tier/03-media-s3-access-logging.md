# Mini-Step 4.1c: Enable S3 Server Access Logging on `voiceseek-prod-media-043699392309`

**Step:** Step 4 — Managed Production Data Tier (`step-04-managed-data-tier`)  
**Mini-Step:** `4.1c`  
**Previous:** [02-media-s3-lifecycle-rule.md](./02-media-s3-lifecycle-rule.md) (`voiceseek-media-cost-optimization` Enabled)  
**Next:** `04-create-deploy-artifacts-s3-bucket.md` (`voiceseek-prod-deploy-artifacts-043699392309`)

---

## Where to Go in the AWS Console

1. On your current **`voiceseek-prod-media-043699392309`** page, click **`voiceseek-prod-media-043699392309`** in the top breadcrumb (`Amazon S3 / Buckets / voiceseek-prod-media-043699392309 / Lifecycle configuration`).
2. Click the **`Properties`** tab (3rd tab).
3. Scroll down to **`Server access logging`** and click **`Edit`**.

---

## Quick Reference Table (`Edit Server access logging` Screen)

| # | Exact Console Field Name | Value to Put | Cost Impact | Mutability |
|---|---|---|---|---|
| 1 | **Server access logging** | **`Enable`** | Free (only pennies per GB logged) | Mutable anytime |
| 2 | **Destination** | Click **`Browse S3`** → select **`s3://voiceseek-prod-vpc-flow-logs-043699392309`** *(type/append `/s3-access-logs/media/`)* → **`s3://voiceseek-prod-vpc-flow-logs-043699392309/s3-access-logs/media/`** | `$0.00` idle | Mutable anytime |
| 3 | **Log object key format** *(if shown)* | **`Date-based partitioning`** *(recommended — `[DestinationPrefix][YYYY]/[MM]/[DD]/...` for fast Athena queries!)* | Free | Mutable anytime |

> [!CAUTION]
> **Classic Production Disaster to Avoid (`Infinite Log Loop`):**
> * **NEVER** set a bucket's Server Access Logging destination to **the same bucket** (`voiceseek-prod-media-043699392309` logging into itself)! Writing each log file generates a new PUT event, which writes another log file, creating an infinite exponential billing loop.
> * Always route logs into a **separate logging bucket** (`voiceseek-prod-vpc-flow-logs-043699392309/s3-access-logs/media/`).

---

## Field-by-Field Deep Dive

### 1. Why Enable Server Access Logging When CloudTrail Also Exists?
* **Compliance & Forensics:** Records every single HTTP request (`GET`, `PUT`, `DELETE`, `403 AccessDenied`, requestor IP, User-Agent, latency, object key) made against your Media bucket—even anonymous denied probes.
* **Why Date-Based Partitioning?** Organizes log files by `YYYY/MM/DD` automatically so Amazon Athena can query a single day's audit logs in seconds instead of scanning the entire bucket.
* **Why `voiceseek-prod-vpc-flow-logs-043699392309` works cleanly as destination:**
  * S3 Server Access Logging does **not** support `SSE-KMS` encrypted destination buckets without extra KMS key policies, whereas `voiceseek-prod-vpc-flow-logs-043699392309` uses **`SSE-S3`**, which works seamlessly—and the S3 Console automatically grants `logging.s3.amazonaws.com` write permission on the destination bucket when you click **`Save changes`**!

---

## Verification & Immediate Next Step

1. Set **Server access logging = `Enable`**, **Destination = `s3://voiceseek-prod-vpc-flow-logs-043699392309/s3-access-logs/media/`**, and **Log object key format = Date-based partitioning** (if shown), then click **`Save changes`**.
2. Send a screenshot of **`Properties → Server access logging`** showing **`Enabled`** to proceed to **Mini-Step `4.1d`: Create Deploy Artifacts S3 Bucket (`voiceseek-prod-deploy-artifacts-043699392309`)**!
