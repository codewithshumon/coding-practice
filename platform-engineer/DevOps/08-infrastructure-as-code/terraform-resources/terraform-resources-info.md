# Terraform Resources (Blocks, Dependencies, `for_each` & Lifecycle)

## Short Summary (TL;DR)
* **What it is:** The fundamental building block (`resource "<type>" "<name>"`) describing an actual managed infrastructure object—VPC, S3 bucket, EC2, RDS, IAM role, or DNS record.
* **How it works:** Terraform builds a **dependency graph (DAG)** from implicit references (`aws_vpc.main.id`), provisions independent resources in parallel, and maps each block to an entry in state.
* **Real-world production use:** Creating clean multi-item sets using **`for_each`** (safe stable keys!) over `count`, and protecting prod DBs/buckets with **`lifecycle { prevent_destroy = true }`**.
* **Cost:** **`$0.00` (Free)**; billed only for the cloud resources provisioned.

---

## 1. `for_each` vs `count` (Critical Best Practice!)
Using `count` with a list causes **index shifting**—deleting item `[0]` forces Terraform to destroy and recreate `[1]`, `[2]`, `[3]`! Always prefer **`for_each` over maps/sets** so each resource has a stable key.

---

## 2. How Does It Work?
1. **Lifecycle Meta-Arguments:**
   * `prevent_destroy = true` (blocks accidental deletion of prod RDS/S3/KMS!)
   * `create_before_destroy = true` (zero-downtime replacement of Launch Templates/certs!)
   * `ignore_changes = [desired_count, tags]` (prevents fighting autoscalers or external controllers!)
2. **Data Sources (`data`):** Read-only lookup of *existing* resources (latest AMI ID, caller account ID, availability zones) without managing them.
3. **Explicit Refactoring:** Rename resources safely using `moved {}` blocks (zero destroy/recreate!).

---

## 3. How It Is Used in Real-World Production Apps
* **Safe Evolution:** Pair `prevent_destroy` on stateful resources with `moved {}` blocks when refactoring modules.

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
