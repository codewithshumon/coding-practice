# Azure Backup (Recovery Services & Backup Vaults)

## Short Summary (TL;DR)
* **What it is:** Azure's centralized, managed **backup & ransomware-recovery service** (the Azure equivalent of **AWS Backup**) for Azure VMs, Managed Disks, Azure Files, Blob Storage, and Azure PostgreSQL.
* **How it works:** A **Backup Policy** defines daily/weekly schedules and retention; encrypted recovery points are stored in a **Recovery Services Vault** or **Backup Vault** with **Soft Delete** and **Immutable Vault** (WORM) protection.
* **Real-world production use:** Guarantees automated daily/weekly backups of production Postgres databases, VM disks, and file shares—with Cross-Region Restore (GRS) and immutable protection against ransomware.
* **Cost:** Billed per protected instance (`~$5–$10/mo` per VM/DB) **plus backup storage consumed (`~$0.022–$0.045/GB-month` depending on LRS vs GRS)**.

---

## 1. What Is Azure Backup?
**Azure Backup** centralizes backup scheduling, encryption, compliance reporting, and immutable retention across Azure compute, disk, file, and database resources.

---

## 2. How Does It Work?
1. **Vaults:** `Recovery Services Vault` (VMs, Disks, Azure Files) and `Backup Vault` (PostgreSQL Flexible Server, AKS, Blobs).
2. **Immutable Vault & Soft Delete:** Prevents any admin or attacker from deleting backups before their retention period expires (keeps deleted backups for 14+ days).
3. **Cross-Region Restore (GRS):** Replicates backups to Azure's paired region so you can restore even if an entire Azure region goes offline.

---

## 3. How It Is Used in Real-World Production Apps
* **Compliance & Ransomware Defense:** Production subscriptions enforce **Azure Policy** so every VM/Postgres database tagged `env: prod` is automatically enrolled in Azure Backup with **Immutable Vault** enabled.

---

## 4. What Is the Cost?
* **Protected Instance Fee:** `~$5/mo` (small VM/DB) to `~$10/mo` (larger VMs > 50 GB).
* **Backup Storage:** `~$0.022/GB-month` (LRS) or `~$0.045/GB-month` (GRS cross-region).
* **AKS Backup:** Charged per namespace/disk snapshot stored (`~$0.05/GB-mo` snapshot storage).
