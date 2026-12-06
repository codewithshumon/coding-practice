# Google Cloud KMS (Key Management Service)

## Short Summary (TL;DR)
* **What it is:** GCP's managed cryptographic key and HSM service (the GCP equivalent of **AWS KMS**)—creates and rotates **Customer-Managed Encryption Keys (CMEK)** for Cloud Storage, Cloud SQL, GKE etcd Secrets, and Artifact Registry.
* **How it works:** Keys live inside **KeyRings** in a specific region/multi-region; you configure automatic rotation (e.g., every 90 days) and grant `cloudkms.cryptoKeyEncrypterDecrypter` to Google service agents.
* **Real-world production use:** Required by SOC2/HIPAA/PCI compliance to control encryption keys for production databases, GKE Secrets, and backups, with instant key revocation if needed.
* **Cost:** **`$0.06` per active software key version/month** (much cheaper than AWS KMS `$1/mo`!) + **`$0.03` per 10,000 operations** (`Cloud HSM` keys are `$1/key/mo`).

---

## 1. What Is Cloud KMS?
**Cloud KMS** manages symmetric and asymmetric encryption keys (AES-256, RSA, EC) with Hardware Security Module (Cloud HSM) and External Key Manager (Cloud EKM) options.

---

## 2. How Does It Work?
1. **KeyRing $\rightarrow$ CryptoKey $\rightarrow$ KeyVersion:** Create a KeyRing in `us-central1` (match your Cloud SQL/GKE region!), set a 90-day automatic rotation schedule.
2. **CMEK Integration:** Point GKE `databaseEncryption`, Cloud SQL, and GCS buckets at your KMS Key ID.

---

## 3. How It Is Used in Real-World Production Apps
* **GKE Application-Layer Secrets Encryption:** Encrypts Kubernetes `Secret` objects inside `etcd` using your own Cloud KMS key.

---

## 4. What Is the Cost?
* **Software Key Version:** **`$0.06/month`** per active version (`16x` cheaper than AWS KMS!).
* **HSM Key Version:** `$1.00/month` (first 2,000 keys).
* **Operations:** `$0.03` per 10,000 cryptographic operations.
