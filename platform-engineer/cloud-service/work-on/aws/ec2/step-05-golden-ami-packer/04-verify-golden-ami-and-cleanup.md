# Step 5 — Mini-Step 5.4: Verify Golden AMI (`ami-096aab03fcd2eeab9`) & Clean Up Temporary Packer Artifacts

## Goal
Confirm your KMS-encrypted Golden AMI **`ami-096aab03fcd2eeab9`** (`voiceseek-prod-base-v1-1796843065`) is **`Available`**, and clean up the two temporary Packer artifacts left behind when CloudShell disconnected during the KMS snapshot copy (`70N0Qry` + stopped `i-036628b5546f734f8`).

---

## Verified Golden AMI Record (Used in Step 6 & Step 7!)
* **AMI ID:** `ami-096aab03fcd2eeab9`
* **AMI Name:** `voiceseek-prod-base-v1-1796843065`
* **Architecture / OS:** `arm64` / Ubuntu Server 24.04 LTS (`noble`)
* **Encryption:** KMS-encrypted with `voiceseek-prod-kms` (`2c0f4c51-bd14-4da7-8aa7-e2cd8542cbb9`)
* **Pre-Baked Stack:** Node.js `22.24.0`, Nginx, AWS CLI v2 (`aarch64`), Amazon CloudWatch Agent (`arm64`), `postgresql-client-16`, `chrony`, `ufw`, `fail2ban`, `unattended-upgrades`, non-login `voiceseek` user, `/opt/voiceseek/{frontend,backend,dialer}`, `/run/voiceseek` (`tmpfs`), and tuned `/etc/sysctl.d/99-voiceseek.conf`.

---

## Cleanup Steps (Keep `ami-096aab03fcd2eeab9`, Delete Packer Temp Artifacts!)

### 1. Deregister Temporary Unencrypted AMI `70N0Qry` (`ami-0cea334dca6c730db`)
1. On **EC2 → AMIs**, select **ONLY `70N0Qry` (`ami-0cea334dca6c730db`)**.
   > *(Double-check you do **NOT** select `ami-096aab03fcd2eeab9`!)*
2. Click **`Actions` → `Deregister AMI`**.
3. Check **`Delete associated snapshots`** (if shown by the new console modal) and confirm **`Deregister AMI`**.
   *(If not auto-deleted by the modal, go to **Elastic Block Store → Snapshots**, verify the snapshot description mentions `ami-0cea334dca6c730db`, and delete that snapshot only — keep the snapshot belonging to `ami-096aab03fcd2eeab9`!)*

### 2. Terminate Stopped Packer Builder EC2 Instance (`i-036628b5546f734f8`)
1. Go to **EC2 → Instances**.
2. Select **`i-036628b5546f734f8`** (`Stopped`, `t4g.micro`).
3. Click **`Instance state` → `Terminate (delete) instance`** → confirm **`Terminate`**.
   *(This permanently deletes its attached `20 GiB gp3` EBS volume so you don't pay EBS storage for a dead build VM.)*

---

## Pause / Cost Control Summary (If Stopping for Today)
* **Running EC2 Instances After Cleanup:** **`0`** (`$0.00` EC2 compute).
* **Golden AMI Storage (`ami-096aab03fcd2eeab9`):** ~$0.15–$0.25/month for compressed snapshot blocks — keep it ready for Step 6 & Step 7!
* **Optional Overnight Pause for RDS:** On **Aurora and RDS → Databases → `voiceseek-prod-db` → Actions → `Stop temporarily`**, you can pause `voiceseek-prod-db` for up to 7 days *(though `db.t4g.micro` and `cache.t4g.micro` are also covered by Free Tier 750 hrs/mo)*.
* **Note on NAT Gateway & Interface Endpoints:** Those ~$2.50/day combined resources are covered by your **`$102.52` credits** until we resume Step 6 (only delete them when fully finished with the EC2 track in final teardown!).
