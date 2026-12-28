# AWS Backups (Snapshots, AWS Backup, PITR & Restore Drills)

## Short Summary (TL;DR)
* **What it is:** Automated, encrypted, point-in-time recovery copies across **RDS, EBS, EFS, DynamoDB, and S3**—protecting against human typos (`DROP TABLE`), ransomware, bugs, and regional disasters.
* **How it works:** **AWS Backup** centralizes retention schedules, **cross-region/cross-account copies**, and immutable **Backup Vault Lock (WORM)** across services using tags.
* **Real-world production use:** Pairing automated daily/PITR backups with **RPO/RTO targets** and running **regular automated restore drills** — *"an untested backup is not a backup!"*
* **Cost:** Incremental snapshot storage (changed blocks only!): **EBS snapshots `$0.05/GB-month`**, RDS automated backups free up to 100% of allocated DB size.

---

## 1. Snapshots vs True Backups (3-2-1 Rule)
A snapshot sitting inside the *same compromised AWS account* can be deleted by an attacker or bad script. Copy critical backups to a **separate locked backup account / region**!

---

## 2. How Does It Work?
1. **RPO vs RTO:**
   * **RPO (Recovery Point Objective):** Maximum acceptable *data loss* in time (e.g., 5 min via RDS PITR).
   * **RTO (Recovery Time Objective):** Maximum acceptable *downtime* to restore (e.g., 30 min).
2. **Service Defaults:** RDS (automated backups + continuous WAL/binlog PITR up to 35 days), DynamoDB (PITR 35 days), S3 (**Versioning + Object Lock**), EBS (incremental snapshots), EKS (**Velero**).
3. **Immutable Protection:** Enable **AWS Backup Vault Lock** (compliance mode) to block even root/admins from deleting backups early (ransomware defense!).

---

## 3. How It Is Used in Real-World Production Apps
* **Quarterly Restore GameDay:** Restore last night's RDS snapshot into an isolated test subnet, run row-count/integrity checks, time RTO, and destroy the test DB.

---

## 4. What Is the Cost?
* **EBS Snapshots:** `$0.05/GB-mo` (incremental); **AWS Backup** orchestrator adds minimal extra fee beyond snapshot storage.
