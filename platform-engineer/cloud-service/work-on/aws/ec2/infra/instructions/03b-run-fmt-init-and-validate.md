# Mini-Step T3b: Run `terraform fmt -check`, `terraform init` & `terraform validate` (Hands-On CLI)

**Track:** Traditional EC2 Without Docker — Terraform IaC Blueprint (`ec2/infra/`)  
**Mini-Step:** `T3b` (Local CLI Verification of `T1`–`T3` — **`$0.00`**, zero AWS resources created)  
**Instruction Locations (Kept in Sync):**
- `/mnt/D/acoscale-company/voiceseek/infra/instructions/03b-run-fmt-init-and-validate.md`
- `/mnt/D/coding-practice/platform-engineer/cloud-service/work-on/aws/ec2/infra/instructions/03b-run-fmt-init-and-validate.md`  
**Previous:** [`03-security-groups-and-waf.md`](./03-security-groups-and-waf.md) (`security-waf.tf`)  
**Next:** `04-iam-kms-and-secrets.md` (`iam-kms-secrets.tf`)

---

## Quick Overview (What You Will Run)

| Order | Exact Command | What It Checks / Creates | AWS Cost / Impact |
|---|---|---|---|
| **1** | `cd /mnt/D/acoscale-company/voiceseek/infra` | Enters the directory containing your `.tf` files | `$0.00` — Shell navigation only |
| **2** | `terraform fmt -check` | Checks HCL formatting without modifying files | `$0.00` — Offline local check |
| **3** | `terraform init` | Downloads `hashicorp/aws` plugin & writes `.terraform.lock.hcl` | `$0.00` — Registry download only |
| **4** | `terraform validate` | Validates syntax, types & cross-file references (`T1`–`T3`) | `$0.00` — Offline local check |

---

## Command-by-Command Deep Dive (Every Line, Flag & Result Explained)

### Command 1: Move Into Your Terraform Working Directory
```bash
cd /mnt/D/acoscale-company/voiceseek/infra
```
* **Every part of the command:**
  * `cd` = Change Directory.
  * `/mnt/D/acoscale-company/voiceseek/infra` = Path holding `versions.tf`, `providers.tf`, `variables.tf`, `vpc.tf`, and `security-waf.tf`.
* **Why we run it:** Terraform automatically reads **every `*.tf` file** in your *current working directory* (non-recursively — it does not load files inside `instructions/`). If you run `terraform` from `~`, Terraform prints `Error: No configuration files`.
* **What happens after running it:** Your terminal prompt switches into `.../voiceseek/infra`. Nothing is modified on disk or in AWS.

---

### Command 2: Check Canonical HCL Formatting (`terraform fmt -check`)
```bash
terraform fmt -check
```
* **Every part of the command:**
  * `terraform` = The Terraform CLI binary installed at `~/.local/bin/terraform` (`v1.10.5`).
  * `fmt` = Format subcommand that checks/applies HashiCorp's official HCL style rules (2-space indentation, aligned `=` signs, consistent blank lines).
  * `-check` = **Dry-run flag**: tells Terraform *"report if any file needs formatting, do NOT edit files yet."* *(Useful optional flags: `-diff` shows exact line diffs; running `terraform fmt` without `-check` auto-formats all `.tf` files in place.)*
* **Why we run it:**
  1. Keeps every teammate's `.tf` files formatted identically so Git PR diffs show real infrastructure changes instead of whitespace noise.
  2. CI/CD pipelines (GitHub Actions / CodeBuild) almost always fail PRs if `terraform fmt -check` exits non-zero.
* **What happens after running it:**
  * **If all files are already cleanly formatted:** Outputs **nothing** and exits with code **`0`**.
  * **If any file has misaligned spacing:** Prints the filename(s) (e.g., `vpc.tf`) and exits with code **`3`**. Fix it by running `terraform fmt` (and remember to copy the formatted `.tf` file to the mirror folder too, or tell me to sync it!).

---

### Command 3: Initialize Providers & Backend (`terraform init`)
```bash
terraform init
```
* **Every part of the command:**
  * `terraform init` = Initializes the current Terraform working directory. *(No extra flags needed right now because `backend "s3"` in `versions.tf` is intentionally commented for local learning.)*
* **Why we run it:**
  * `versions.tf` declares **`hashicorp/aws ~> 5.80`**, but `.tf` files are plain text — Terraform cannot talk to AWS or run `validate`/`plan` until it downloads the compiled Go provider plugin binary.
* **What happens on disk & network after running it (`$0.00`):**
  1. Reads `versions.tf` (`required_version >= 1.9.0` and `hashicorp/aws ~> 5.80`).
  2. Initializes the **local backend** (touches **zero** AWS APIs).
  3. Connects to `registry.terraform.io` over HTTPS and downloads the latest matching `5.x` AWS provider binary (`~600+ MB`) into **`.terraform/`** (hidden directory ignored by `.gitignore`!).
  4. Writes **`.terraform.lock.hcl`** (a tiny dependency lockfile recording the exact downloaded provider version and SHA-256 checksums — **this file SHOULD be committed to Git** so teammates and CI download the exact same provider binary).
  5. Prints green **`Terraform has been successfully initialized!`**.

---

### Command 4: Validate Configuration Syntax & Graph (`terraform validate`)
```bash
terraform validate
```
* **Every part of the command:**
  * `terraform validate` = Runs Terraform's internal compiler/validator across all `.tf` files in the directory.
* **Why we run it:**
  * Verifies there are zero typos, missing required arguments, wrong types, or broken references across [`versions.tf`](../versions.tf), [`providers.tf`](../providers.tf), [`variables.tf`](../variables.tf), [`vpc.tf`](../vpc.tf), and [`security-waf.tf`](../security-waf.tf) — **especially confirming `vpc.tf`'s cross-file reference `aws_security_group.tiers["vpce"].id` matches `security-waf.tf`!**
* **What happens after running it (`$0.00`):**
  * **Offline only:** Makes **zero** AWS API calls and does **not** require `terraform.tfvars` or `TF_VAR_db_password` yet (it checks variable definitions/types, not live values).
  * **Expected output:**
    ```text
    Success! The configuration is valid.
    ```

---

## Common Gotchas & Troubleshooting
* **Gotcha 1 — Running `terraform validate` BEFORE `terraform init`:**
  * Fails with `Missing required provider` because Terraform needs the downloaded AWS provider schema inside `.terraform/` to validate AWS resource arguments!
* **Gotcha 2 — Seeing `.terraform/` and `.terraform.lock.hcl` in `git status`:**
  * `.terraform/` stays **untracked** thanks to [`infra/.gitignore`](../.gitignore).
  * `.terraform.lock.hcl` **appears as untracked** — that's intentional in real production! You commit `.terraform.lock.hcl` to Git, never `.terraform/`.
* **Gotcha 3 — Does `validate` check AWS account quotas or live AWS resources?**
  * **No!** `terraform validate` only checks your `.tf` code structure. Checking against live AWS happens later in `terraform plan` (which we will run after finishing `T7`!).
