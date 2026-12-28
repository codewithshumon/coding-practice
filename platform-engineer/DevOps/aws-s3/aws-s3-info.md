# AWS S3 (Simple Storage Service, Lifecycle, Security & Hosting)

## Short Summary (TL;DR)
* **What it is:** AWS's infinitely scalable **object storage** service engineered for **99.999999999% (11 nines) durability**—storing files, backups, static websites, logs, data lakes, and Terraform state.
* **How it works:** Stores immutable objects (up to 5 TB each) addressed by `(bucket, key)` inside regional **buckets**, with optional **versioning**, **encryption (SSE-S3/KMS)**, **lifecycle rules**, and **event triggers**.
* **Real-world production use:** Hosting React/Next.js SPAs behind CloudFront (**OAC**), storing DB/Velero backups, Terraform remote state, ALB/CloudTrail logs, and pre-signed direct user uploads.
* **Cost:** **S3 Standard `$0.023/GB-month`** (5 GB free tier 12 mo); **Glacier Instant/Deep Archive** drops to `$0.004–$0.00099/GB-month`.

---

## 1. What Is S3?
S3 is object storage (flat key namespace over HTTP API), *not* a POSIX filesystem—use EBS for databases or EFS for shared network filesystems.

---

## 2. How Does It Work?
1. **Security Baseline (Every Bucket!):** Enable **Block Public Access** ON, enforce HTTPS-only bucket policy (`aws:SecureTransport: false` deny), enable default encryption (SSE-S3 or KMS), and turn on **versioning** for critical data/state.
2. **Storage Classes & Lifecycle:** Auto-transition old logs/backups: `Standard` → `Standard-IA` (30d) → `Glacier Deep Archive` (90d+) → `Expire` (365d).
3. **Free Private Access:** Add a **free S3 VPC Gateway Endpoint** so private EC2/EKS traffic bypasses NAT Gateway `$0.045/GB` fees!

---

## 3. How It Is Used in Real-World Production Apps
* **Direct Uploads:** Backend signs a short-lived **pre-signed URL** so browsers upload large images/videos straight to S3 without choking API servers.

---

## 4. What Is the Cost?
* **S3 Standard:** `$0.023/GB-mo` + small PUT/GET request fees + egress (free to CloudFront!).
