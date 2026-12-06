# AWS S3 (Simple Storage Service)

## Short Summary (TL;DR)
* **What it is:** Virtually unlimited, serverless **object storage** in AWS designed for **99.999999999% (11 nines) durability**—stores files (images, videos, backups, logs, static sites, Terraform state) as objects inside buckets.
* **How it works:** Data is stored as key-value objects (`bucket/path/file.ext` + metadata) automatically replicated across at least 3 Availability Zones in a region, accessed over HTTPS REST APIs or SDKs.
* **Real-world production use:** User uploads (avatars/PDFs via Pre-Signed URLs), static React/Next.js frontend hosting behind CloudFront, Terraform remote state (`tfstate`), database backups, and data lakes/log archives.
* **Cost:** Extremely cheap—**S3 Standard is `~$0.023/GB-month`**, plus tiny per-request fees (`$0.005` per 1,000 PUTs, `$0.0004` per 1,000 GETs) and internet egress (`~$0.09/GB`, or `$0` to CloudFront).

---

## 1. What Is S3?
**Amazon Simple Storage Service (S3)** is object storage—not a traditional POSIX filesystem like EBS or EFS. You cannot mount it as a Linux OS root drive, but you can store any number of files (from 0 bytes to 5 TB per object) without ever provisioning disk capacity.

Core concepts:
* **Bucket:** Globally unique top-level container in a specific AWS region (e.g., `my-company-prod-assets`).
* **Object:** The file + key (path) + metadata (Content-Type, custom headers).
* **Storage Classes:** `Standard` (frequent access), `Standard-IA` (infrequent), `Glacier Instant/Flexible/Deep Archive` (long-term compliance archives), and `Intelligent-Tiering` (auto-moves objects based on access).

---

## 2. How Does It Work?
1. **Upload & Replication:** When you upload an object via HTTPS (`PUT`), S3 automatically stores redundant copies across **3+ Availability Zones** in that region before returning `200 OK` (11 nines of durability).
2. **Security & Access Control:**
   * **Block Public Access:** Enabled by default—all buckets are private unless explicitly opened.
   * **IAM Policies & Bucket Policies:** Control who/which service can `s3:GetObject` or `s3:PutObject`.
   * **Encryption:** Every new object is encrypted at rest by default (`SSE-S3` AES-256 or customer-managed `SSE-KMS`).
3. **Lifecycle Policies & Versioning:** Versioning keeps previous versions of overwritten/deleted files; Lifecycle rules automatically transition old logs to Glacier or expire them after 90 days.

---

## 3. How It Is Used in Real-World Production Apps
* **Direct Browser Uploads via Pre-Signed URLs:** Instead of routing 50 MB video/image uploads through your Node/Python/Go API server, the API generates a short-lived **Pre-Signed URL** (valid 60 seconds), and the browser uploads directly to S3.
* **Static Frontend + Media Assets:** React/Vite SPAs and user media sit in a **private** S3 bucket served globally over HTTPS by **CloudFront** (using Origin Access Control / OAC).
* **Terraform Remote State:** Stores `terraform.tfstate` securely with encryption and state locking.
* **Backups, Audit Logs & Data Lakes:** Stores RDS snapshots, ALB/CloudTrail access logs, Loki/Prometheus long-term chunks, and Parquet analytics datasets.
* **Production Best Practices:**
  * Keep **Block Public Access = ON** on all buckets (even static sites—serve via CloudFront OAC instead).
  * Enable **Versioning** on critical buckets (state files, user data) and set **Lifecycle expiration** on temp/log buckets.

---

## 4. What Is the Cost?
S3 bills on **3 main dimensions** (plus data transfer):
1. **Storage (`per GB-month` in `us-east-1`):**
   * **S3 Standard:** `~$0.023/GB-month` (`1 TB` ≈ `~$23.50/mo`).
   * **S3 Standard-IA:** `~$0.0125/GB-month` (minimum 30-day storage + retrieval fee).
   * **S3 Glacier Deep Archive:** `~$0.00099/GB-month` (`1 TB` ≈ `~$1/mo`—great for 7-year compliance archives).
2. **API Requests:**
   * `PUT` / `POST` / `LIST`: `~$0.005` per 1,000 requests.
   * `GET` / `SELECT`: `~$0.0004` per 1,000 requests.
3. **Data Transfer:**
   * Uploading *into* S3 is **free**.
   * S3 $\rightarrow$ **CloudFront** is **free** (`$0/GB`).
   * S3 $\rightarrow$ **EC2 in the same region** is **free** (`$0/GB`).
   * S3 $\rightarrow$ **Internet directly** costs `~$0.09/GB` (after 100 GB/month free).

**Free Tier:** 5 GB of S3 Standard storage, 20,000 `GET` requests, and 2,000 `PUT` requests/month for the first 12 months.
