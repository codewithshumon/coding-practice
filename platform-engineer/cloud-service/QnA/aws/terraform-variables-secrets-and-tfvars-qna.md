# Terraform Variables, `.tfvars`, `sensitive = true` & Secrets Hygiene Q&A

**Provider:** Terraform (`HCL Input Variables`)  
**Topic:** `variable` Blocks (`default` vs Required), `terraform.tfvars` vs `terraform.tfvars.example`, `sensitive = true`, `TF_VAR_*` Environment Variables, and Variable Precedence

---

## Q1: How do Terraform input `variable` blocks, `terraform.tfvars` vs `terraform.tfvars.example`, `sensitive = true`, and `TF_VAR_*` environment variables work together, what is Terraform's variable precedence order, and why does `sensitive = true` alone NOT protect secrets inside state?

### Short Summary

Terraform **`variables.tf`** defines the *schema* (name, `type`, `description`, optional `default`, and `sensitive` flag) so your `.tf` resources stay reusable across environments without hardcoding IDs or passwords. Non-secret environment values live locally in a git-ignored **`terraform.tfvars`** file (copied from the committed **`terraform.tfvars.example`** template), while secrets like `db_password` are injected at runtime via **`export TF_VAR_db_password="..."`** or CI/CD secret variables.

Crucially, **`sensitive = true` only hides a value from CLI terminal output** (`plan`/`apply` prints `(sensitive value)`). Terraform **still writes that value in plaintext inside `terraform.tfstate`**, which is why `.gitignore` (`*.tfstate`) + encrypted remote S3 state are non-negotiable!

---

### Detailed Explanation

#### 1. Easy Mental Model: Function Signature vs Safe Config vs Password Env Var

* **`variables.tf` = Function Parameters:** Declares *"to build VoiceSeek, you MUST give me `golden_ami_id` and `db_password`; if you don't specify `vpc_cidr`, I'll default to `10.0.0.0/16`."*
* **`terraform.tfvars.example` = Safe Blank Form in Git:** Shows new teammates every field they need (using safe non-secret examples) without leaking real passwords.
* **`terraform.tfvars` = Your Local Filled-In Form (Git-Ignored):** Lives only on your laptop or secure runner.
* **`TF_VAR_db_password` = In-Memory Secret Injection:** Passes the RDS password straight from your shell or GitHub/CodeBuild secret store into Terraform RAM without ever touching a `.tfvars` file on disk.

---

#### 2. How Terraform Variable Precedence Works (Lowest → Highest Priority)

When the same variable is set in multiple places, Terraform resolves it in strict order (**later wins**):

1. `default` inside [`variables.tf`](file:///mnt/D/coding-practice/platform-engineer/cloud-service/work-on/aws/ec2/infra/variables.tf#L1-L67) *(lowest)*
2. Environment variables (`TF_VAR_<name>`, e.g., `TF_VAR_db_password`)
3. `terraform.tfvars` (loaded automatically if present)
4. `terraform.tfvars.json`
5. Any `*.auto.tfvars` or `*.auto.tfvars.json` (alphabetical order)
6. `-var-file="prod.tfvars"` on the CLI
7. `-var="key=value"` on the CLI *(highest — overrides everything else)*

**Gotcha:** If Terraform sees a variable in `variables.tf` with **no `default`** (`acm_certificate_arn`, `golden_ami_id`, `github_connection_arn`, `db_password`, `alert_email`) and none of sources 2–7 provide it, `terraform plan` stops and prompts interactively (or fails in non-interactive CI).

---

#### 3. Explaining Everything We Configured (`variables.tf` + `terraform.tfvars.example` + `.gitignore`)

| Mechanism | Exact Configuration | Why We Chose It |
|---|---|---|
| **Defaults in `variables.tf`** | `aws_region` (`us-east-2`), `project_name` (`voiceseek`), `environment` (`prod`), `vpc_cidr` (`10.0.0.0/16`), `domain_name` (`voiceseek.shumon.site`), `github_repo` (`acoscale/voiceseek`), `monthly_budget_limit_usd` (`10.00`) | Sensible VoiceSeek production defaults; keeps `.tfvars` short while still allowing staging overrides (`-var="environment=staging"`). |
| **Required Inputs (No Default)** | `acm_certificate_arn`, `golden_ami_id`, `github_connection_arn`, `alert_email`, `db_password` | Account-specific ARNs, Packer AMIs, emails, and secrets must be supplied explicitly per environment. |
| **`sensitive = true` on `db_password`** | Marks `var.db_password` as sensitive in [`variables.tf`](file:///mnt/D/coding-practice/platform-engineer/cloud-service/work-on/aws/ec2/infra/variables.tf#L52-L56) | Prevents `terraform plan`/`apply` CI logs from printing the database password in plaintext. |
| **`terraform.tfvars.example`** | Committed template with real non-secret VoiceSeek ARNs/IDs and `TF_VAR_db_password` comment | Lets any engineer run `cp terraform.tfvars.example terraform.tfvars` safely while keeping `db_password` off disk. |
| **`.gitignore` Negation Rule** | `*.tfvars` + `!terraform.tfvars.example` | Blocks accidental commit of `terraform.tfvars` or `prod.tfvars` while keeping the `.example` template in Git. |

---

#### 4. How Variables & Secrets Are Managed in Real-World Production

1. **Prefer AWS-Generated Secrets (`manage_master_user_password = true`) or Random Provider:**
   * Rather than humans typing `TF_VAR_db_password`, modern RDS Terraform setups set `manage_master_user_password = true` so AWS RDS + Secrets Manager auto-generate and rotate the password without humans ever seeing it (eliminating secrets from `terraform.tfstate` too!).
2. **Environment-Specific `.tfvars` Directories (`environments/dev.tfvars`, `environments/prod.tfvars`):**
   * Teams store **non-secret** differences (instance types, desired ASG counts, domain names) in `environments/dev.tfvars` vs `prod.tfvars`, and pass `-var-file=environments/prod.tfvars` in CI pipelines.
3. **Add `validation {}` Blocks & Ephemeral Values (Terraform 1.10+):**
   * Production `variables.tf` files add `validation` rules (e.g., checking `aws_region` or CIDR regex) to fail fast on typos before hitting AWS APIs, and Terraform `1.10+` introduces `ephemeral = true` variables/resources for secrets that should not even be stored in state.

---

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — `sensitive = true` Does NOT Encrypt State:**
  * `sensitive = true` only redacts console/CI logs (`(sensitive value)`). Anyone who can read `terraform.tfstate` in S3 can still read the password in plaintext JSON!
* **Gotcha 2 — Forgetting `!` Negation Order in `.gitignore`:**
  * Putting `!terraform.tfvars.example` *before* `*.tfvars` won't un-ignore it in `.gitignore` — negation (`!`) must come **after** `*.tfvars`.
* **Gotcha 3 — `TF_VAR_` Variable Naming Is Case-Sensitive:**
  * `variable "db_password"` **must** be exported as `TF_VAR_db_password` (exact match after `TF_VAR_`, lowercase `db_password`), NOT `TF_VAR_DB_PASSWORD`.
