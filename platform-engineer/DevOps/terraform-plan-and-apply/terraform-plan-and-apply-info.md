# Terraform `plan` and `apply` (Saved Plan Files & Safe CI Reviews)

## Short Summary (TL;DR)
* **What it is:** Terraform's signature two-step workflow—**`plan`** previews every exact create, modify, and **destroy** before touching AWS; **`apply`** executes those changes against real APIs.
* **How it works:** `plan` reads live APIs + `tfstate` + `.tf` files and prints a diff (`+` create, `~` update in-place, `-/+` **replace/destroy!**, `-` destroy). Save the exact preview with **`-out=tfplan`** so `apply` runs *zero surprises*.
* **Real-world production use:** Running `terraform plan` automatically as a **PR comment** on every pull request, then executing `terraform apply tfplan` *only* after merge + approval.
* **Cost:** **`$0.00` (Free)**.

---

## 1. Always Read `-/+` (Replace) Lines Twice!
The scariest bugs in Terraform happen when someone changes an immutable field (like an RDS subnet group or KMS key) and skims past `-/+ must be replaced`—accidentally wiping a database!

---

## 2. How Does It Work?
1. **Safe Two-Step CLI:**
   ```bash
   terraform plan -out=tfplan
   terraform show tfplan        # inspect exact diff
   terraform apply tfplan       # executes ONLY the reviewed plan!
   ```
2. **CI Exit Code Trick:** `terraform plan -detailed-exitcode` returns `0` (clean), `1` (error), `2` (diff present) — perfect for drift checks!
3. **Avoid `-auto-approve` Locally:** Reserve `-auto-approve` (or better: saved `tfplan`) strictly for reviewed CI merge pipelines.

---

## 3. How It Is Used in Real-World Production Apps
* **Targeted Bootstrap Exception:** Use `-target=` *only* for rare initial bootstrapping or emergencies—never as a normal workflow (it leaves partial state drift).

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
