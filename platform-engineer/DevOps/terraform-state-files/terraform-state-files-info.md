# Terraform State Files (`terraform.tfstate` Internals & Security)

## Short Summary (TL;DR)
* **What it is:** The JSON mapping database (`terraform.tfstate`) tracking the exact link between your `.tf` resource blocks and real-world cloud IDs, attributes, dependencies, and outputs.
* **How it works:** During `plan`/`apply`, Terraform refreshes live API state against `tfstate` to calculate the exact diff (`+ create`, `~ update`, `- destroy`) and writes the updated JSON atomically.
* **Real-world production use:** Storing state **encrypted remotely** (S3/GCS/Azure Blob) with versioning enabled—**never committing `*.tfstate` to Git**, never hand-editing JSON!
* **Cost:** **`$0.00` (Free)**; S3 state bucket costs pennies/month.

---

## 1. Why State Files Must Be Treated Like Secrets
Terraform state stores **every attribute returned by provider APIs in plaintext**—including generated RDS passwords, TLS private keys, and tokens—even when marked `sensitive = true`!

---

## 2. How Does It Work?
1. **Safe CLI Inspection (Never Edit Manually!):**
   * `terraform state list` (list managed addresses)
   * `terraform state show aws_vpc.main` (inspect stored attributes)
   * `terraform state mv old new` (or better: declarative **`moved {}`** block!)
   * `terraform state rm <addr>` (stop tracking *without* destroying real resource!)
2. **Blast-Radius Split:** Keep state files **small & layered** (`network`, `data`, `eks`, `apps`) rather than one giant monolithic `all.tfstate`!

---

## 3. How It Is Used in Real-World Production Apps
* **Recovery Safety Net:** Always enable **S3 Versioning** on your state bucket so accidental corruption can be restored from the previous version in seconds.

---

## 4. What Is the Cost?
* **S3 bucket for state:** Usually **`< $0.10/month`**.
