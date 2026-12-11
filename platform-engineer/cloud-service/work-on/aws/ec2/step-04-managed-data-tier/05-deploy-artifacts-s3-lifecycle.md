# Mini-Step 4.1e: Add 30-Day Build Expiration Lifecycle Rule on `voiceseek-prod-deploy-artifacts-043699392309`

**Step:** Step 4 — Managed Production Data Tier (`step-04-managed-data-tier`)  
**Mini-Step:** `4.1e`  
**Previous:** [04-create-deploy-artifacts-s3-bucket.md](./04-create-deploy-artifacts-s3-bucket.md) (`voiceseek-prod-deploy-artifacts-043699392309`)  
**Next:** `06-create-db-and-cache-subnet-groups.md` (`RDS DB Subnet Group` + `ElastiCache Subnet Group` — `$0.00` FREE)

---

## Where to Go in the AWS Console

1. Click **`Create bucket`** on your current screen to create **`voiceseek-prod-deploy-artifacts-043699392309`**.
2. Click **`voiceseek-prod-deploy-artifacts-043699392309`** in the Buckets list → open the **`Management`** tab → click **`Create lifecycle rule`**.

---

## Quick Reference Table (`Create lifecycle rule` Screen)

| # | Exact Console Field Name | Value to Put | Cost Impact | Mutability |
|---|---|---|---|---|
| 1 | **Lifecycle rule name** | `voiceseek-expire-old-deploy-builds` | Free | Mutable anytime |
| 2 | **Choose a rule scope** | **`Apply to all objects in the bucket`** + check **`I acknowledge...`** | Free | Mutable anytime |
| 3 | **Lifecycle rule actions** | Check ONLY: (1) **`Permanently delete noncurrent versions of objects`** (4th box) and (2) **`Delete expired object delete markers or incomplete multipart uploads`** (5th box) | Prevents infinite CI/CD build storage bloat! | Mutable anytime |
| 4 | **Permanently delete noncurrent versions** | Days after objects become noncurrent: **`30`** \| Number of newer versions to retain: **`5`** | Keeps last 5 versions for rollback! | Mutable anytime |
| 5 | **Expired delete markers & incomplete multipart uploads** | Check **`Delete expired object delete markers`** + **`Delete incomplete multipart uploads`** → **`7`** days | Prevents orphaned CI upload bills | Mutable anytime |

> [!CAUTION]
> **NEVER Check `Expire current versions of objects` on a Deploy Bucket!**  
> If you expire **current** objects after 30 days and a service hasn't deployed in 31 days, an Auto Scaling scale-out event on Day 32 would fail with `404 NoSuchKey` trying to download the current release bundle! Only expire **noncurrent (superseded)** versions while retaining the **`5`** newest backup versions.

---

## Field-by-Field Deep Dive

### 1. Why Keep `5` Newer Noncurrent Versions + `30` Days?
* Every CI/CD deploy (`AWS CodePipeline / CodeBuild → S3`) uploads a new `bundle.tar.gz` version to `frontend/`, `backend/`, or `dialer/`.
* Retaining at least **`5` newer noncurrent versions** guarantees that even if you deploy 6 broken releases in one day, your previous working versions remain available for instant rollback — while anything older than `30` days (beyond the latest 5) is automatically purged so your S3 bill stays tiny.

---

## Verification & Immediate Next Step

1. Confirm **`voiceseek-expire-old-deploy-builds`** shows **`Enabled`** under `Management → Lifecycle rules`.
2. Send a screenshot of the saved Lifecycle rule — next (`4.2a`) we create your **RDS DB Subnet Group** & **ElastiCache Subnet Group** (`$0.00` FREE), and review the exact hourly cost options before launching RDS Multi-AZ, RDS Proxy, and ElastiCache Redis!
