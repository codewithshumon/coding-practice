# Google Cloud Storage (GCS)

## Short Summary (TL;DR)
* **What it is:** GCP's unified, serverless **object storage** service (the GCP equivalent of **AWS S3** / **Azure Blob Storage**) with **11 nines (99.999999999%) durability**.
* **How it works:** Stores objects in globally unique buckets (`Standard`, `Nearline`, `Coldline`, `Archive`) with **single-API** access across all tiers, **Uniform Bucket-Level Access (IAM)**, **Signed URLs**, and **Autoclass** automatic tiering.
* **Real-world production use:** Direct browser uploads via Signed URLs, static frontend hosting behind Cloud CDN, Terraform remote state (`gcs` backend), GKE/Cloud SQL backups, and BigQuery data lakes.
* **Cost:** **Standard Regional storage is `$0.020/GB-month`** (`us-central1`), **Nearline `$0.010/GB`**, **Coldline `$0.004/GB`**, **Archive `$0.0012/GB`** (+ Class A/B ops and egress `~$0.12/GB` to internet, `$0` to Cloud CDN/same-region compute).

---

## 1. What Is Cloud Storage?
**Google Cloud Storage (GCS)** stores unstructured files of any size with strong global consistency and automatic encryption at rest (Google-managed or Cloud KMS).

---

## 2. How Does It Work?
1. **Location Types:** `Region` (lowest cost/latency), `Dual-Region` (HA across 2 regions), `Multi-Region` (`US`/`EU`/`ASIA`).
2. **Storage Classes & Autoclass:** `Standard` (hot) $\rightarrow$ `Nearline` (30-day min) $\rightarrow$ `Coldline` (90-day min) $\rightarrow$ `Archive` (365-day min). **Autoclass** moves objects automatically based on access patterns.
3. **Security:** Enable **Uniform Bucket-Level Access** + **Public Access Prevention** (`enforced`) on all private buckets.

---

## 3. How It Is Used in Real-World Production Apps
* **Terraform State + Media + Backups:** Stores `terraform.tfstate` (with native GCS object locking), user media via short-lived **V4 Signed URLs**, and Loki/Prometheus long-term chunks.

---

## 4. What Is the Cost?
* **Always-Free Tier:** **5 GB/month** Regional Standard storage (`us-west1`/`us-central1`/`us-east1`) + 5,000 Class A & 50,000 Class B ops.
* **Standard (Regional `us-central1`):** **`$0.020/GB-month`** (Multi-region `US`: `$0.026/GB-mo`).
* **Archive:** **`$0.0012/GB-month`** (with retrieval fees `$0.05/GB`).
* **Internet Egress:** `~$0.12/GB` (Cloud CDN cache fill is much cheaper / free from origin depending on tier).
