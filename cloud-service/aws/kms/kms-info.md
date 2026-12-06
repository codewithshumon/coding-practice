# AWS KMS (Key Management Service)

## Short Summary (TL;DR)
* **What it is:** AWS's managed **Hardware Security Module (HSM) & encryption key service**—creates and controls the cryptographic keys used to encrypt data at rest across S3, RDS, EBS, ECR, Secrets Manager, and EKS Kubernetes `Secrets`.
* **How it works:** Keys never leave KMS's FIPS 140-3 validated hardware; AWS services send small Data Encryption Keys (DEKs) to KMS via **Envelope Encryption** to encrypt/decrypt data while enforcing strict **Key Policies** + **CloudTrail** logging.
* **Real-world production use:** Enforces Customer Managed Keys (CMKs) with automatic annual key rotation on production RDS databases, EBS volumes, S3 buckets, and EKS etcd Secrets encryption.
* **Cost:** **`$1.00/month` per Customer Managed Key (CMK)** + **`$0.03` per 10,000 API calls** (AWS-managed default keys like `aws/s3` are **`$0/mo`**).

---

## 1. What Is KMS?
**AWS Key Management Service (KMS)** is the central vault for cryptographic keys. Instead of managing raw AES keys on servers, you manage KMS key ARNs and permissions.

---

## 2. How Does It Work?
1. **Envelope Encryption:** Your 10 GB RDS snapshot isn't sent to KMS—KMS generates a unique **Data Key** for RDS, encrypts the Data Key with your KMS Master Key, and RDS encrypts the data locally at full disk speed.
2. **Key Policy + IAM:** Every KMS key has a **Key Policy** controlling who can administer the key (`kms:Create*`, `kms:ScheduleKeyDeletion`) vs. who can only use it (`kms:Encrypt`, `kms:Decrypt`).
3. **Audit & Safety:** Every `Decrypt` call is recorded in CloudTrail, and KMS enforces a **7–30 day waiting period** before deleting a key so nobody can accidentally brick all encrypted backups instantly.

---

## 3. How It Is Used in Real-World Production Apps
* **EKS Envelope Encryption:** Encrypts Kubernetes `Secret` objects stored inside `etcd` using a KMS CMK.
* **Cross-Account Backups & Compliance (SOC2 / HIPAA / PCI):** Using a **Customer Managed Key (CMK)** is required when sharing encrypted RDS/EBS snapshots across AWS accounts or when compliance mandates annual key rotation (`enable_key_rotation = true`).
* **Production Best Practices:**
  * Enable **automatic annual key rotation** on all symmetric CMKs.
  * Separate **Key Admins** (Terraform/Security) from **Key Users** (EKS/RDS/S3).

---

## 4. What Is the Cost?
* **AWS-Owned / AWS-Managed Keys (`aws/s3`, `aws/ebs`):** **`$0.00/month`**.
* **Customer Managed Key (CMK):** **`$1.00/month`** per key.
* **API Requests:** **`$0.03` per 10,000 requests** (for high-volume S3 buckets, enable **S3 Bucket Keys** to cut KMS API calls by up to **99%**!).

**Free Tier:** 20,000 requests/month free (key storage of `$1/mo` per CMK is not free).
