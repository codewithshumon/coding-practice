# Mini-Step 4.1b: Add Cost-Optimization Lifecycle Rule on `voiceseek-prod-media-043699392309`

**Step:** Step 4 — Managed Production Data Tier (`step-04-managed-data-tier`)  
**Mini-Step:** `4.1b`  
**Previous:** [01-create-media-s3-bucket.md](./01-create-media-s3-bucket.md) (`voiceseek-prod-media-043699392309` created)  
**Next:** `03-media-s3-access-logging.md` (Enable Server Access Logging on `voiceseek-prod-media-043699392309`)

---

## Where to Go in the AWS Console

* On your current **`voiceseek-prod-media-043699392309`** bucket screen, click the **`Management`** tab (6th tab, right after `Metrics`).
* Under **Lifecycle rules**, click **`Create lifecycle rule`**.

---

## Quick Reference Table (`Create lifecycle rule` Screen)

| # | Exact Console Field Name | Value to Put | Cost Impact | Mutability |
|---|---|---|---|---|
| 1 | **Lifecycle rule name** | `voiceseek-media-cost-optimization` | Free | Mutable anytime |
| 2 | **Choose a rule scope** | **`Apply to all objects in the bucket`** + check **`I acknowledge...`** | Free | Mutable anytime |
| 3 | **Lifecycle rule actions** | Check: (1) **`Transition current versions of objects between storage classes`** *(1st box)*, (2) **`Permanently delete noncurrent versions of objects`** *(4th box)*, (3) **`Delete expired object delete markers or incomplete multipart uploads`** *(5th box)* | **Saves 40–82% S3 cost!** | Mutable anytime |
| 4 | **Transition current versions → Transition 1** | **`Intelligent-Tiering`** \| Days after object creation: **`30`** | Saves up to 40% | Mutable anytime |
| 5 | **Transition current versions → Transition 2** *(click `Add transition`)* | **`Glacier Instant Retrieval`** \| Days after object creation: **`90`** *(check acknowledgment if shown)* | `$0.004/GB/mo` (vs `$0.023/GB` Standard!) | Mutable anytime |
| 6 | **Permanently delete noncurrent versions** | Days after objects become noncurrent: **`30`** \| Number of newer versions to retain: **`1`** (or leave blank) | Stops infinite version bloat | Mutable anytime |
| 7 | **Expired delete markers & incomplete multipart uploads** | Check **`Delete expired object delete markers`** + **`Delete incomplete multipart uploads`** → **`7`** days | Prevents hidden zombie upload bills! | Mutable anytime |

---

## Field-by-Field Deep Dive

### 1. Current Version Transitions (`30d → Intelligent-Tiering`, `90d → Glacier Instant Retrieval`)
* **Why This Matters for VoiceSeek:**
  * Most customer call recordings are replayed within the first 7–30 days (`S3 Standard`: `$0.023/GB/mo`).
  * After **30 days**, **`Intelligent-Tiering`** automatically shifts rarely-played recordings into Infrequent Access (`-40%` cost) with **zero retrieval fees**.
  * After **90 days**, **`Glacier Instant Retrieval`** drops storage cost to **`$0.004/GB/mo`** (`~82%` cheaper than Standard!) while still letting users play old compliance recordings in **milliseconds** (no 3–5 hour Glacier restore wait!).
* **FinOps Gotcha (`<128 KB` Minimum Object Size):** AWS charges a tiny monitoring/transition fee if transitioning millions of tiny `<128 KB` objects. If you store tiny metadata JSON alongside large `.mp3`/`.wav` recordings, filter by prefix `recordings/` or set `Minimum object size = 128 KB` if needed!

### 2. Noncurrent Version Expiration (`30 days`)
* Since **Bucket Versioning** is Enabled, deleted or overwritten files stay hidden as **noncurrent versions** and keep billing you forever unless a Lifecycle Rule cleans them up. Purging noncurrent versions after **30 days** gives a 30-day safety net while capping storage bills.

### 3. Incomplete Multipart Upload Cleanup (`7 days` — Classic FinOps Interview Question!)
* When Dialer/Backend EC2 crashes mid-upload (`MultipartUpload`), S3 stores those orphaned partial chunks invisibly (**not shown** in the normal `Objects` browser!) and bills you forever. Setting **`Delete incomplete multipart uploads = 7 days`** is a mandatory FinOps best practice on every production bucket.

---

## Verification & Immediate Next Step

1. Verify all 3 Lifecycle rule actions and exact day counts (`30` → `Intelligent-Tiering`, `90` → `Glacier Instant Retrieval`, `30` days noncurrent delete, `7` days incomplete multipart upload delete), then click **`Create rule`**.
2. Send a screenshot of the created rule under **`Management → Lifecycle rules`** to move to **Mini-Step `4.1c`: Server Access Logging**!
