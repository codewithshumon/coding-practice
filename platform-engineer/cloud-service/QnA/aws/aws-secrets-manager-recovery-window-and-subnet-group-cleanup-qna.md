# AWS Secrets Manager Recovery Window & Subnet Group Cleanup Q&A

**Services:** AWS Secrets Manager, Amazon RDS (`DBSubnetGroup`), Amazon ElastiCache (`CacheSubnetGroup`), Terraform (`v1.10.5`)  
**Topic:** `InvalidRequestException` (`already scheduled for deletion`), `aws secretsmanager delete-secret --force-delete-without-recovery`, `recovery_window_in_days = 0`, and Leftover `DBSubnetGroupAlreadyExists` / `CacheSubnetGroupAlreadyExists` Cleanup

---

## Q1: Why did `CreateSecret` fail with `"a secret with this name is already scheduled for deletion"`, and how does `--force-delete-without-recovery` fix it?

### Short Summary

By default, deleting an AWS Secrets Manager secret does **not** erase it immediately — AWS puts it into a mandatory **7-to-30 day Recovery Window** (`Scheduled for deletion`) to protect production teams from accidental deletion. While a secret sits in that recovery window, **its name (`voiceseek/prod/jwt`) remains locked** across the region, so Terraform fails with `InvalidRequestException`. Running **`aws secretsmanager delete-secret --force-delete-without-recovery`** immediately purges the pending secret and frees the name right away (`$0.00`).

---

### Detailed Explanation

#### 1. Easy Mental Model: A Reserved Nameplate Sitting in the Office "30-Day Lost & Found"

* Normal Secret Deletion is like throwing a keycard into a **30-day "Undo Bin"** with your name still reserved on the locker. If someone tries to issue a brand-new locker under that exact name (`voiceseek/prod/jwt`) the next week, the front desk says *"Sorry, that name is still held in the Undo Bin!"*
* Passing **`--force-delete-without-recovery`** tells AWS: *"Empty the Undo Bin permanently right now — I want to reuse that exact secret name today."*

#### 2. How Secrets Manager Deletion States Work Under the Hood

1. **Normal Console / Default Delete:** Marks the secret `DeletedDate = now + 7..30 days`. Hidden from default list views (`aws secretsmanager list-secrets` hides them unless `--include-planned-deletion` is passed), yet **still reserves the exact secret name**.
2. **During the Recovery Window:** Any `CreateSecret` call with the same `Name` fails with HTTP `400 InvalidRequestException`.
3. **`--force-delete-without-recovery`:** Immediately destroys all versions & metadata (works even on secrets **already** pending deletion!), freeing the name within seconds (`DeletionDate = now`).

#### 3. Explaining Everything We Ran

| Command | Action | Result |
|---|---|---|
| `aws secretsmanager delete-secret --secret-id voiceseek/prod/jwt --force-delete-without-recovery --region us-east-2` | Purges `voiceseek/prod/jwt` out of pending deletion immediately | Freed `voiceseek/prod/jwt` so `iam-kms-secrets.tf` could create a fresh secret encrypted with the new KMS key. |
| Same for `voiceseek/prod/telephony` & `voiceseek/prod/db` | Purges both remaining Step-10 secrets | Removed all 3 `InvalidRequestException` blockers for `$0.00`. |

#### 4. How It Is Used in Real-World Production

* **Never Force-Delete Live Production Secrets Blindly:** In live production with real customer secrets or third-party API keys, engineers keep a **30-day recovery window** (`recovery_window_in_days = 30`) so accidental `terraform destroy` never causes irreversible secret loss.
* **Ephemeral Lab / Sandboxes:** In automated test/rebuild environments where secrets are re-created under identical names (`${project}/${env}/db`), setting **`recovery_window_in_days = 0`** in Terraform allows instant `terraform destroy` → `terraform apply` rebuilds without 7-day name lockouts!

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — "I Deleted It in the Console, Why Can't I Recreate It?":** One of the most common AWS/Terraform exam & interview gotchas! Deleting in the Console defaults to `30` days (`7` days minimum in UI), so **`terraform apply` fails on re-runs** unless you purge with `--force-delete-without-recovery` (or restore via `restore-secret` and `terraform import`).
* **Gotcha 2 — Hidden Pending Secrets:** Regular `aws secretsmanager list-secrets` hides pending-deletion secrets! Always pass **`--include-planned-deletion`** when debugging name collisions.

---

## Q2: Why did `voiceseek-prod-db-subnet-group` and `voiceseek-prod-cache-subnet-group` throw `AlreadyExists` even after deleting the old RDS and ElastiCache instances?

### Short Summary

An RDS **DB Subnet Group** (`voiceseek-prod-db-subnet-group`) and ElastiCache **Cache Subnet Group** (`voiceseek-prod-cache-subnet-group`) are **separate `$0.00` wrapper resources** — AWS does **not** automatically delete them when you delete the RDS database or Redis/Valkey cluster. Because each old Step-10 subnet group was still bound to the old deleted VPC's subnet IDs, Terraform couldn't recreate them under those names until we ran **`delete-db-subnet-group`** and **`delete-cache-subnet-group`**.

---

### Detailed Explanation

#### 1. Easy Mental Model: Deleting the House vs. Removing the Mailing Address Label

* The RDS DB (`voiceseek-prod-db`) and Valkey cluster (`voiceseek-prod-redis`) are the actual buildings (which cost money per hour).
* The **Subnet Groups** are just address cards listing *"Place databases inside Subnets A, B, C of VPC X."* When you demolished the buildings and deleted VPC X in Step 10, the two free `$0.00` address cards stayed sitting in the RDS/ElastiCache filing cabinet — still pointing at dead subnets in deleted VPC X!

#### 2. Explaining What We Deleted & Why

| Resource Left Over | Error Before Cleanup | Command Run | Cost Impact |
|---|---|---|---|
| **`voiceseek-prod-db-subnet-group`** | `DBSubnetGroupAlreadyExists` | `aws rds delete-db-subnet-group --db-subnet-group-name ...` | `$0.00` |
| **`voiceseek-prod-cache-subnet-group`** | `CacheSubnetGroupAlreadyExists` | `aws elasticache delete-cache-subnet-group --cache-subnet-group-name ...` | `$0.00` |

#### 3. How It Works Under the Hood During `terraform apply`

1. Deleting both old subnet groups clears their names immediately (`< 1` second).
2. On the next `terraform apply`, Terraform creates fresh `aws_db_subnet_group.main` and `aws_elasticache_subnet_group.main` pointing at your **new** VPC's `data` subnets (`2a`, `2b`, `2c`), and immediately launches `voiceseek-prod-db` and `voiceseek-prod-redis` inside them.
3. Because both are now inside `terraform.tfstate`, future **`terraform destroy`** automatically deletes the subnet groups right after RDS & Valkey terminate!

#### 4. How It Is Used in Real-World Production

* **VPC Replacement / Disaster Recovery Drills:** Whenever migrating a database architecture into a new VPC CIDR or clean Terraform state, platform teams always clean up or rename DB/Cache Subnet Groups because subnet groups are permanently pinned to one VPC (`cannot change VPC ID in place`).

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — Subnet Group VPC Immutability:** You cannot edit a DB or Cache Subnet Group to move it from `vpc-old` to `vpc-new`; you must **delete and recreate** (or use a different name).

---

## Q3: In `iam-kms-secrets.tf` and `storage-data.tf`, why did we set `recovery_window_in_days = 0`, and when should we NOT set it to `0`?

### Short Summary

Setting **`recovery_window_in_days = 0`** inside `aws_secretsmanager_secret` tells Terraform to pass `ForceDeleteWithoutRecovery = true` automatically during **`terraform destroy`**, so tearing down a practice/staging environment lets you immediately recreate `voiceseek/prod/*` secrets without hitting a 7-day lockout. In **long-lived customer production**, however, you keep **`recovery_window_in_days = 30`** (and `deletion_protection = true` on RDS) so accidental destruction is recoverable!

---

### Detailed Explanation

#### 1. Comparing Environments

| Setting | Sandbox / Practice / Reproducible Lab (`voiceseek` IaC) | Live Customer Production |
|---|---|---|
| **`recovery_window_in_days`** | **`0`** *(instant purge on `terraform destroy`)* | **`30`** *(safe 30-day undo window)* |
| **`restore-secret` needed?** | No — clean `destroy` → `apply` cycles | Yes, if a critical secret is accidentally deleted |
| **Risk if destroyed** | None (we repopulate dev/lab values) | **Permanent loss** of third-party tokens/signing keys if backups don't exist |

#### 2. How Terraform Uses `recovery_window_in_days`

* Inside `iam-kms-secrets.tf` and `storage-data.tf`:
  ```hcl
  recovery_window_in_days = 0
  ```
* When you run **`terraform destroy`** at the end of this EC2 lab, Terraform automatically purges `voiceseek/prod/jwt`, `voiceseek/prod/telephony`, and `voiceseek/prod/db` with zero 7-day lockouts if you ever re-run `terraform apply`!

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — Only Console Deletions Caused Today's Issue:** Today's `InvalidRequestException` happened ONLY because those 3 secrets were originally created & deleted manually during Console Steps 3–10 (which used AWS's default recovery window), **before** Terraform took ownership with `recovery_window_in_days = 0`.
