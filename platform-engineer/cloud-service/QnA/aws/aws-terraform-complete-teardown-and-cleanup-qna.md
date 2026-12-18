# AWS Complete Stack Teardown (`terraform destroy` & Full Account Wipe) Q&A

**Services:** Terraform (`v1.10.5`), Amazon S3 (Versioning & Flow Logs), Amazon EC2 / AMI / EBS Snapshots, CloudWatch Logs, KMS, CodePipeline, RDS, ElastiCache, AWS Budgets & SNS  
**Topic:** Step-by-Step Full Deletion (`1`-by-`1` Order), Purging S3 Versions & Delete Markers, The `vpc-flow-logs` Buffered Write Race Condition, Non-Terraform Leftovers (`deregister-image` → `delete-snapshot`, CloudWatch Log Groups), and Zero-Leftover Verification (`$0.00/hr`)

---

## Q1: Why must all `3` S3 buckets be purged of Versions & Delete Markers before `terraform destroy`, and why did `vpc-flow-logs` still throw `BucketNotEmpty` once at the very end?

### Short Summary

Because **`voiceseek-prod-media`** and **`voiceseek-prod-deploy-artifacts`** have **S3 Versioning Enabled**, a normal `aws s3 rm --recursive` only writes **`DeleteMarker`** records and leaves every old object version hidden inside the bucket — causing `terraform destroy` to fail with **`409 BucketNotEmpty`**. Even after purging all versions across all 3 buckets, **`voiceseek-prod-vpc-flow-logs`** threw `BucketNotEmpty` once at the end because active **VPC Flow Logs** wrote one final buffered batch *after* our empty script ran and *just before* `aws_flow_log.vpc` was destroyed!

---

### Detailed Explanation

#### 1. Easy Mental Model: Emptying a Shredder Bin While Someone Is Still Dropping Paper Into It

* **Versioning = Infinite History Drawer:** Calling `aws s3 rm` on a versioned bucket only tapes a *"Deleted"* sticker (`DeleteMarker`) over each file while keeping the hidden originals in the drawer. AWS won't destroy the cabinet (`DeleteBucket`) until every original `VersionId` AND every `DeleteMarker` is purged via **`s3api delete-objects`**!
* **Flow Logs Race Condition:** While `terraform destroy` spent ~6 minutes tearing down ALBs, ASGs, NAT Gateway, RDS, and Valkey, the active VPC was still capturing flow logs and flushed one final log file into `voiceseek-prod-vpc-flow-logs-043699392309` before `aws_flow_log.vpc` finished deleting. Once `aws_flow_log.vpc` + `aws_vpc.main` + `media` bucket were destroyed, nothing could write again — so a 2-second `aws s3 rm` + `terraform destroy` deleted it cleanly!

#### 2. Comparing Normal `rm` vs. Full Version Purge

| Bucket | Versioning Enabled? | What Leftover Blocked Delete? | Exact Fix |
|---|---|---|---|
| **`voiceseek-prod-media-...`** | Yes | Old versions + delete markers | `list-object-versions` → `delete-objects` (`Versions` + `DeleteMarkers`) |
| **`voiceseek-prod-deploy-artifacts-...`** | Yes | CodePipeline ZIPs + 3 `bundle.tar.gz` versions | `list-object-versions` → `delete-objects` (`Versions` + `DeleteMarkers`) |
| **`voiceseek-prod-vpc-flow-logs-...`** | No (unversioned) | Buffered VPC Flow Log batch delivered mid-destroy | Re-run `aws s3 rm --recursive` *after* VPC/Flow Log is gone → `terraform destroy` |

#### 3. How It Is Used in Real-World Production

* **Why We Keep `force_destroy = false` in Production Terraform:** Setting `force_destroy = true` lets a single mistaken `terraform destroy` erase terabytes of customer media/backups instantly. Production Terraform keeps `force_destroy = false` on stateful buckets so engineers must explicitly empty them as an intentional second guardrail!

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — Unversioned vs. Versioned `DeleteBucket`:** Even `1` tiny `0`-byte `DeleteMarker` inside an otherwise empty versioned bucket blocks `DeleteBucket` (`BucketNotEmpty`). Always delete **both** `Versions[]` and `DeleteMarkers[]`!

---

## Q2: In what exact reverse order did `terraform destroy` tear down all `156` resources cleanly (without hitting VPC dependency deadlocks)?

### Short Summary

Manual Console teardown often gets stuck on **"VPC has dependencies"** because you must hunt down hidden ENIs across ALBs, NAT Gateways, Interface Endpoints, EC2 ASGs, RDS, and ElastiCache. **`terraform destroy` solved the entire DAG automatically in reverse dependency order**: stopping EC2/ALBs/Endpoints/NAT/RDS/Valkey first so every Elastic Network Interface detached cleanly *before* deleting the Subnets and `aws_vpc.main` (`1s`)!

---

### Detailed Explanation

#### 1. Observed Reverse Teardown Order (Top → Bottom)

1. **CI/CD & Policies First (`< 5s`):**
   * `aws_iam_role_policy.codepipeline`, `aws_codepipeline.main`, `aws_iam_role_policy.codebuild`, `aws_codebuild_project.pipeline`, `aws_iam_role.codepipeline`, `aws_iam_role.codebuild`
   * EC2 IAM policies (`ec2_scoped`, `ec2_managed`), `aws_kms_alias.main` (`alias/voiceseek-prod-kms`), SSM parameters, Secrets (`jwt`, `telephony`, `db` with `recovery_window_in_days = 0`)
2. **Ingress Edge & Routing Rules (`< 5s`):**
   * `aws_wafv2_web_acl_association.public_alb` → `aws_wafv2_web_acl.alb`
   * `aws_lb_listener` / `_rule`, Security Group `chained` + `cidr` + `egress` rules, Data Network ACL rules → `aws_network_acl.data`
   * `aws_flow_log.vpc`, S3 bucket sub-configs (`logging`, `versioning`, `public_access_block`, `encryption`, `lifecycle`), FinOps (`budget`, `sns_subscription`, `sns_policy`, `sns_topic`)
3. **Compute & Load Balancers (~`1m 35s`):**
   * `aws_autoscaling_policy.cpu` → `aws_autoscaling_group.tiers` (`dialer`, `frontend`, `backend` — terminates all running EC2s!) → `aws_launch_template.tiers` → `aws_lb_target_group.tiers`
   * `aws_lb.public` (`20s`) & `aws_lb.internal` (`20s`)
4. **VPC Gateways & Endpoints (~`1m`–`2m 49s`):**
   * `aws_nat_gateway.main` (`1m 03s`) → `aws_eip.nat` (`1s`) & `aws_internet_gateway.main` (`1s`)
   * `aws_vpc_endpoint.s3` (`6s`) & all 6 `aws_vpc_endpoint.interface` (`ssm`, `ssmmessages`, `ec2messages`, `secretsmanager`, `logs`, `monitoring` — `~2m 28s`–`2m 49s`)
   * Route table associations & route tables (`public`, `private_app`, `data`)
5. **Managed Data Tier (~`2m`–`4m 23s`):**
   * `aws_db_instance.postgres` (`voiceseek-prod-db`, `1m 55s` because `deletion_protection = false`, `skip_final_snapshot = true`) → `aws_db_subnet_group.main` (`1s`)
   * `aws_elasticache_replication_group.valkey` (`voiceseek-prod-redis`, `4m 23s`) → `aws_elasticache_subnet_group.main` (`0s`)
6. **Subnets, Security Groups, EC2 Roles, VPC & KMS Key (~`3s`):**
   * EC2 Instance Profiles → `aws_iam_role.ec2` (`frontend`, `backend`, `dialer`)
   * S3 Buckets (`media`, `deploy_artifacts`, then `vpc_flow_logs` after clearing final buffered log)
   * All `9` Subnets (`public`, `private_app`, `data`), all `8` Security Groups (`tiers`), and `aws_vpc.main` (`1s`!)
   * **`aws_kms_key.main`** → AWS KMS schedules key deletion (`PendingDeletion`, minimum **7 days**, **`$0.00/mo`** immediately!)

#### 2. Why `terraform destroy` Never Gets Stuck on VPC ENIs Like Manual Console Deletes

* Terraform reads the dependency edges in `terraform.tfstate` and waits patiently for every ENI owner (`ELB`, `NAT`, `VPCE`, `EC2`, `RDS`, `ElastiCache`) to report **`Destruction complete`** *before* issuing `DeleteSubnet` or `DeleteVpc`!

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — KMS Keys Never Delete Instantly (`7`–`30` Days Minimum):** AWS enforces a mandatory `7`-to-`30` day waiting window on Customer-Managed KMS keys (`ScheduleKeyDeletion`). Even `terraform destroy` only transitions it to `PendingDeletion` — you pay **`$0.00/mo`** the moment it enters `PendingDeletion`, and AWS purges it automatically after 7 days!

---

## Q3: Which AWS resources live OUTSIDE `terraform.tfstate` and must be deleted separately so NOTHING is left behind?

### Short Summary

`terraform destroy` only removes resources recorded inside **`terraform.tfstate`**. Any artifact created **by external tools (`Packer`)**, **dynamically at runtime (`CodeBuild`, `RDS`, `CloudWatch Agent`)**, or **as a prerequisite (`ACM`, `CodeConnections`)** stays in AWS until you remove it separately — especially **EBS Snapshots** (which still bill `~$0.05/GB-mo` if forgotten!).

---

### Detailed Explanation

#### 1. Complete Non-Terraform Leftover Checklist (`Step 7.2`)

| Leftover Resource | Created By | Ongoing Cost if Left | Exact Deletion Order / Rule |
|---|---|---|---|
| **Golden AMI (`ami-0743d7bec2c3f6ebf`)** | Packer (`packer build`) | `$0.00` metadata | **Must deregister AMI FIRST** (`aws ec2 deregister-image`) before AWS lets you delete its backing snapshot! |
| **Backing EBS Snapshot (`snap-03ebe032045252ddf`)** | Packer (`CreateImage`) | `~$0.05/GB-mo` | Delete right after AMI deregister (`aws ec2 delete-snapshot`) → **`$0.00/mo`**! |
| **CloudWatch Log Groups (`/aws/codebuild/voiceseek-*`, `/aws/rds/instance/...`)** | Auto-created at runtime by CodeBuild, RDS, EC2 CW Agent | `$0.00` under 5 GB (`$0.50/GB` stored over) | Loop `aws logs describe-log-groups` → `aws logs delete-log-group` for clean zero-trace wipe. |
| **ACM Cert (`shumon.site`) & GitHub CodeConnection** | Manual Prerequisite (`Step 1`) | **`$0.00/mo`** | Keep (`$0.00`) if reusing for EKS/next track, OR delete (`acm delete-certificate` / `codeconnections delete-connection`) for 100% wipe. |
| **AWS Billing Budget + SNS (`voiceseek-monthly-budget`)** | Imported FinOps (`Step 4`) | **`$0.00/mo`** (first 2 free) | Destroyed by `terraform destroy` **unless** you run `terraform state rm` on those 4 resources first! |

#### 2. How to Keep Your Free `$0.00` Billing Alert Across Teardowns (`terraform state rm`)

* Because we imported `aws_budgets_budget.monthly` and `aws_sns_topic.billing_alerts` into `terraform.tfstate`, running plain `terraform destroy` deletes your free spend alarm too!
* If you want `terraform destroy` to wipe EC2/VPC/RDS/S3 while **leaving your `$0.00` Billing Alert alive** in AWS, run `terraform state rm` on those 4 addresses *before* `terraform destroy` (removes them from Terraform's checklist without deleting them in AWS!).

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — Snapshot Deletion Fails Before `deregister-image`:** Running `aws ec2 delete-snapshot` while the AMI still points to it fails with `InvalidSnapshot.InUse`. Always run **`deregister-image` → `delete-snapshot`**!

---

## Q4: How do you run a Final Zero-Leftover Verification Sweep (`Step 7.3`) to prove your AWS account is `100%` clean at `$0.00/hr`?

### Short Summary

Never assume teardown finished cleanly just because `terraform destroy` exited `0` — always run a **region-wide read-only verification sweep** across all billable and persistent resource APIs (`VPC`, `EC2`, `AMIs`, `Snapshots`, `RDS`, `ElastiCache`, `ALBs`, `NAT`, `EIPs`, `S3`, `Secrets`, `SSM`, `IAM`, `WAF`, `CodePipeline`, `CodeBuild`, `CloudWatch Logs`) so you have **100% verified proof** that nothing remains running or billing!

---

### Detailed Explanation

#### 1. Why Verification Matters in Production FinOps

* Zombie resources — forgotten **EIPs (`$3.60/mo` unattached)**, **EBS Volumes/Snapshots**, **NAT Gateways**, or **pending-deletion KMS keys** — are the #1 cause of surprise AWS cloud bills after project teardowns!

#### 2. Explaining What Every Check Confirms

| Check Command Target | Expected Clean Output | What Would Alert You |
|---|---|---|
| `ec2 describe-vpcs`, `nat-gateways`, `addresses`, `instances`, `images`, `snapshots`, `volumes` | Only AWS Default VPC (if any); **`0`** `voiceseek` ENIs, NATs, EIPs, AMIs, or snapshots | Any stray `eipalloc` (`$0.005/hr` idle!) or `snap-` (`$0.05/GB-mo`)! |
| `rds describe-db-instances`, `elasticache describe-replication-groups`, `elbv2 describe-load-balancers` | Empty `[]` | Any leftover DB/Redis/ALB still metering per hour! |
| `s3 ls`, `secretsmanager list-secrets --include-planned-deletion`, `ssm get-parameters-by-path`, `logs describe-log-groups` | Empty `[]` for `voiceseek` | Hidden pending-deletion secret or log group! |
| `kms list-aliases` + `describe-key` | Only `PendingDeletion` (`DeletionDate` in 7 days, `$0.00/mo`) | An `Enabled` CMK still billing `$1/mo`! |

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — Check Unattached Elastic IPs (`eipalloc-*`) & Unattached EBS Volumes (`available`):** AWS charges **`$0.005/hr` (`~$3.60/mo`)** for an Elastic IP that is NOT attached to a running instance/NAT, and charges monthly for detached `gp3` EBS volumes! Always verify both are `[]` after teardown.

---

## Q5: What does every single command in the Step 7.3 Zero-Leftover Verification Sweep check (and why do `--filters` like `isDefault=false` and `--include-planned-deletion` matter)?

### Short Summary

Each of the **`5` verification sections (`22` read-only CLI checks, `$0.00`)** inspects a specific layer of AWS — **compute/network, managed data/edge, storage/secrets/logs, and IAM/KMS/account prerequisites** — using exact JMESPath `--query` and `--filters` flags to hide noise (like AWS Default VPC or terminated EC2s) while exposing hidden cost-leaking zombies (unattached EIPs, orphaned EBS snapshots/volumes, or pending-deletion secrets).

---

### Detailed Explanation

#### 1. Easy Mental Model: Turning On All The Lights Before Locking Up The Building

* Walking out after turning off the main breaker isn't enough — you still sweep **5 rooms** with a flashlight:
  1. **Networking Shell (`Non-Default VPCs`)**
  2. **Hourly Compute & Storage (`EC2`, `AMIs`, `Snapshots`, `Volumes`, `EIPs`, `NAT GWs`)**
  3. **Managed Engines (`ALBs`, `RDS`, `ElastiCache`, `WAF`)**
  4. **Storage, Secrets & Runtime Pipelines (`S3`, `Secrets Manager`, `SSM`, `CodeBuild`, `CodePipeline`, `CW Logs`)**
  5. **Identity, Keys & Account Config (`IAM Roles`, `KMS Aliases`, `Budgets`, `ACM`, `CodeConnections`)**

#### 2. Command-by-Command Breakdown

| Section | Command | Specific Filter / Flag | Why We Check It |
|---|---|---|---|
| **1. VPC** | `aws ec2 describe-vpcs --filters "Name=isDefault,Values=false"` | Hides AWS's built-in Default VPC | Confirms `voiceseek-prod-vpc` (`10.0.0.0/16`) and all custom VPCs are gone. |
| **2. EC2/AMI/EBS/NAT** | `aws ec2 describe-instances --filters "Name=instance-state-name,Values=pending,running,stopping,stopped"` | Ignores already-`terminated` history (~1h retention) | Confirms **0** live or stopped EC2 VMs remain. |
| **2. EC2/AMI/EBS/NAT** | `aws ec2 describe-images --owners self` | Only **your** custom AMIs (excludes 100k Ubuntu/AWS AMIs!) | Verifies Packer AMI `ami-0743d7bec2c3f6ebf` was deregistered. |
| **2. EC2/AMI/EBS/NAT** | `aws ec2 describe-snapshots --owner-ids self` & `describe-volumes` | Only **your** EBS snapshots & unattached EBS volumes | Catches paid EBS storage (`~$0.05–$0.08/GB-mo`) left after instance/AMI deletes. |
| **2. EC2/AMI/EBS/NAT** | `aws ec2 describe-addresses` & `describe-nat-gateways --filter "Name=state,Values=pending,available"` | Lists Elastic IPs & active NAT Gateways | Catches the two most common idle hourly charges: unattached EIP (`$0.005/hr`) & NAT GW (`$0.045/hr`). |
| **3. Data & Edge** | `elbv2 describe-load-balancers`, `rds describe-db-instances`, `elasticache describe-replication-groups`, `wafv2 list-web-acls --scope REGIONAL` | Checks Regional edge & database services in `us-east-2` | Confirms Public/Internal ALBs, RDS DB, Valkey cluster, and WAF Web ACL (`$9+/mo`) are gone. |
| **4. Storage & Sec** | `aws s3 ls \| grep voiceseek` | Filters global bucket list for `voiceseek` | Verifies all 3 S3 buckets (`media`, `deploy-artifacts`, `vpc-flow-logs`) deleted cleanly. |
| **4. Storage & Sec** | `aws secretsmanager list-secrets --include-planned-deletion` | Includes hidden pending-deletion secrets | Confirms `jwt`, `telephony`, and `db` are **completely purged** (not sitting in 30-day recovery!). |
| **4. Storage & Sec** | `ssm get-parameters-by-path`, `codebuild list-projects`, `codepipeline list-pipelines`, `logs describe-log-groups` | Filters `/voiceseek` and `contains(..., 'voiceseek')` | Verifies all runtime parameters, CI/CD pipelines, and CloudWatch log groups are cleaned. |
| **5. Identity & Acct** | `iam list-roles`, `kms list-aliases`, `budgets describe-budgets`, `acm list-certificates`, `codeconnections list-connections` | Checks IAM/KMS + `$0.00` account prerequisites | Verifies IAM roles & KMS alias gone, and shows whether `$0.00` Budget / ACM / GitHub CodeConnection remain. |

#### 3. How It Is Used in Real-World Production

* **Automated Post-Destroy CI Gates:** Ephemeral PR preview environments in GitHub Actions run a read-only audit script right after `terraform destroy` and fail the cleanup job if any `available` EBS volume, `eipalloc`, or non-default VPC survives!

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — Terminated EC2s Stay Visible for ~1 Hour:** Without filtering `--filters "Name=instance-state-name,Values=pending,running,stopping,stopped"`, recently terminated ASG/Packer EC2s still appear in `describe-instances` (`terminated`), scaring beginners into thinking VMs are still running (`terminated` = `$0.00`)!
* **Gotcha 2 — Omitting `--include-planned-deletion` on `list-secrets`:** Normal `list-secrets` hides pending-deletion secrets, making you think a name is free when AWS actually still reserves it!
