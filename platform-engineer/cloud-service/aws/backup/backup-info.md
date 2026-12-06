# AWS Backup

## Short Summary (TL;DR)
* **What it is:** AWS's centralized, policy-driven **backup & disaster recovery (DR) service** across RDS, EBS, EFS, DynamoDB, and S3.
* **How it works:** You define a **Backup Plan** (daily/weekly cron, retention period, cross-region copy) targeting resources by tags (`Backup: true`), and store encrypted recovery points in a **Backup Vault** (optionally locked with **Vault Lock / WORM** against ransomware).
* **Real-world production use:** Guarantees immutable, cross-region backups (e.g., `us-east-1` $\rightarrow$ `us-west-2`) and cross-account copies into a locked `Security/Backup` account so even a compromised `prod` admin cannot delete backups.
* **Cost:** AWS Backup orchestration itself is **`$0`**—you pay only for **snapshot storage (`~$0.05/GB-month` warm EBS/RDS, `~$0.01/GB-month` cold)** + cross-region data transfer when copying to another region (`~$0.02/GB`).

---

## 1. What Is AWS Backup?
Instead of managing separate backup scripts in RDS, EBS, EFS, and DynamoDB, **AWS Backup** gives you one central place for backup schedules, compliance reporting, and ransomware-proof **Vault Lock**.

---

## 2. How Does It Work?
1. **Tag-Based Selection:** Tag any production EBS volume, RDS DB, or DynamoDB table with `Backup = daily`—AWS Backup picks it up automatically.
2. **Backup Vault & KMS:** Backups are stored encrypted with a dedicated KMS key inside a Vault.
3. **Vault Lock (WORM — Write Once, Read Many):** Once locked in Compliance mode, **nobody** (not even the AWS Root User!) can delete backups before their retention period expires.
4. **Cross-Region & Cross-Account Copy:** Automatically copies snapshots to a secondary DR region and a separate Backup AWS account.

---

## 3. How It Is Used in Real-World Production Apps
* **Ransomware & Accidental-Delete Protection:** Even if an attacker compromises your `prod` AWS account and deletes RDS, the immutable cross-account backup in the `Backup` account survives.
* **DR Drills:** Platform teams regularly run automated restore tests from AWS Backup to verify RTO/RPO targets.

---

## 4. What Is the Cost?
* **Backup Management/Plans:** **`$0.00` (Free)**.
* **Storage:** Warm EBS/RDS snapshots: **`~$0.05/GB-month`** (incremental—only changed blocks are stored!); EFS warm: `~$0.05/GB-mo`, cold: `~$0.01/GB-mo`; DynamoDB: `~$0.10/GB-mo`.
* **Cross-Region Copy Transfer:** `~$0.02/GB` copied between regions.
