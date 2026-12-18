# Terraform `.tfvars`, `TF_VAR_*` Env Secrets, Credential Export & Git Verification Q&A

**Tools:** Terraform (`v1.10.5`), AWS CLI v2 (`aws configure export-credentials`), Git  
**Topic:** `cp terraform.tfvars.example terraform.tfvars`, `export TF_VAR_db_password`, `eval "$(aws configure export-credentials --format env)"`, and `git status --short`

---

## Q1: What does `cp terraform.tfvars.example terraform.tfvars` do, why are secrets omitted from `.tfvars.example`, and how does Terraform auto-load `terraform.tfvars` vs ignoring it in Git?

### Short Summary

**`cp terraform.tfvars.example terraform.tfvars`** copies the safe, version-controlled template into **`terraform.tfvars`**, which Terraform automatically loads on every `plan`/`apply` without needing a `-var-file` flag. Meanwhile, `infra/.gitignore` (`*.tfvars`) blocks `terraform.tfvars` from ever entering Git, while `!terraform.tfvars.example` keeps the safe template shared with teammates.

---

### Detailed Explanation

#### 1. Easy Mental Model: Copying a Blank Job Application From the Office Template

* **`terraform.tfvars.example` = Shared Blank Form:** Shows exact field names (`acm_certificate_arn`, `golden_ami_id`, `github_connection_arn`) safely committed in Git.
* **`terraform.tfvars` = Your Private Filled-In Copy:** Lives only on your laptop or CI runner; never shared in Git.

#### 2. How It Works Under the Hood

* Whenever you run `terraform plan`, `apply`, or `destroy`, Terraform searches the working directory for `terraform.tfvars` (and `*.auto.tfvars`) automatically and binds those values to `variables.tf`.
* Secrets (`db_password`) are omitted from `.tfvars.example` so nobody accidentally puts a real password in `terraform.tfvars` and forgets.

#### 3. Explaining What You Ran

| Action | Result | Security Impact |
|---|---|---|
| **`cp terraform.tfvars.example terraform.tfvars`** | Creates local `terraform.tfvars` (`845` bytes) | Git-ignored by `*.tfvars`; pre-filled with `e6fc8712-...` ACM ARN & `c59a3675-...` Connection ARN. |

#### 4. How It Is Used in Real-World Production

* Teams commit `environments/dev.tfvars` and `environments/prod.tfvars` **for non-secret sizing** (like `t4g.micro` vs `t4g.medium`) and keep all secrets strictly outside `.tfvars` in environment variables or AWS Secrets Manager.

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — Typo in Filename (`prod.tfvars` vs `terraform.tfvars`):** Only `terraform.tfvars` and `*.auto.tfvars` load automatically! Any other `.tfvars` filename requires explicitly passing `-var-file=prod.tfvars`.

---

## Q2: How does `export TF_VAR_db_password="..."` work with `variable "db_password"` (`sensitive = true`), why is passing passwords in shell RAM safer than storing them in `.tfvars`, and when does `TF_VAR_*` expire?

### Short Summary

Terraform automatically reads any environment variable prefixed with **`TF_VAR_`** (`TF_VAR_db_password` → `var.db_password`). Keeping secrets inside shell RAM (`export`) prevents plaintext passwords from sitting on disk inside `.tfvars` files, and **`sensitive = true`** masks the password as `(sensitive value)` in `plan`/`apply` terminal logs.

---

### Detailed Explanation

#### 1. Easy Mental Model: Whispering the PIN at the Door Instead of Writing It on a Sticky Note

* Writing `db_password` inside `terraform.tfvars` leaves a plaintext file on your SSD that backup tools or accidental `git add -f` could expose. Exporting `TF_VAR_db_password` holds the secret **only in terminal process memory** and vanishes automatically the moment you close that terminal!

#### 2. How It Works Under the Hood

1. Bash stores `TF_VAR_db_password` inside the current shell environment (`export` passes it to child processes like `terraform`).
2. Terraform matches the exact case-sensitive suffix (`db_password`) to `variable "db_password"` in `variables.tf`.
3. `sensitive = true` blocks Terraform from printing the secret value to stdout (`plan`/`apply`).

#### 3. Explaining What You Ran

| Variable | Terraform Target | Lifetime |
|---|---|---|
| **`TF_VAR_db_password`** | `var.db_password` (`storage-data.tf` → RDS + `voiceseek/prod/db`) | Alive **only in this open terminal window** until closed or `unset TF_VAR_db_password`. |

#### 4. How It Is Used in Real-World Production

* CI runners (GitHub Actions / CodeBuild) inject `TF_VAR_*` directly from encrypted CI secrets or prefer **`manage_master_user_password = true`** on `aws_db_instance` so AWS rotates DB passwords directly without humans ever typing `TF_VAR_db_password`.

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — Closing Terminal Wipes `TF_VAR_db_password`:** Opening a new VS Code terminal tab later won't have `TF_VAR_db_password` — Terraform will prompt interactively for `var.db_password` unless you re-export it.
* **Gotcha 2 — Avoid `/`, `@`, `"`, `'`, Space in RDS Passwords:** RDS PostgreSQL & `DATABASE_URL` URI parsing fail or require special escaping if passwords contain `/`, `@`, or quotes.

---

## Q3: What does `eval "$(aws configure export-credentials --format env)"` do under the hood (`eval` + command substitution + `AWS_SESSION_TOKEN`), and why do tools like Terraform and Packer need it after `aws login`?

### Short Summary

**`aws configure export-credentials --format env`** reads your active `aws login` temporary session and prints standard shell `export` lines (`AWS_ACCESS_KEY_ID=...`, `AWS_SECRET_ACCESS_KEY=...`, `AWS_SESSION_TOKEN=...`). Wrapping it in **`eval "$(...)"`** executes those `export` statements directly inside your current shell so **every third-party tool (`Terraform`, `Packer`) inherits temporary credentials** even if its older AWS SDK doesn't support `aws login` natively!

---

### Detailed Explanation

#### 1. Easy Mental Model: Translating a New Digital Passport Into Standard Paper Stamps

* `aws login` (AWS CLI `2.32+`) stores credentials in a modern `~/.aws/login/cache` format. Older HashiCorp binaries (`Terraform 1.10`, `Packer 1.11`) look for classic `AWS_ACCESS_KEY_ID` + `AWS_SECRET_ACCESS_KEY` + `AWS_SESSION_TOKEN` env vars. `export-credentials` translates one into the other!

#### 2. How Each Piece of the Command Works Under the Hood

1. `$(...)` (**Command Substitution**): Runs `aws configure export-credentials --format env` in a subshell and captures its text output (`export AWS_ACCESS_KEY_ID=ASIA...`, `export AWS_SESSION_TOKEN=...`, `export AWS_CREDENTIAL_EXPIRATION=...`).
2. `eval "..."`: Runs those captured `export` commands **inside your current terminal shell** (because a child script alone cannot modify your parent shell's environment variables!).

#### 3. Explaining What You Ran

| Exported Variable | Example Value Prefix | Why Required |
|---|---|---|
| **`AWS_ACCESS_KEY_ID`** | `ASIA...` (Temporary STS key) | Identifies temporary IAM session (`AKIA` = permanent, `ASIA` = temporary). |
| **`AWS_SECRET_ACCESS_KEY`** | Short-lived secret | Signs AWS API requests from Terraform/Packer. |
| **`AWS_SESSION_TOKEN`** | Long STS token | Proves the `ASIA...` key came from an authorized `aws login` session; expires automatically! |

#### 4. How It Is Used in Real-World Production

* Engineers use short-lived STS sessions via **`aws sso login`** / **`aws login`** (never static `AKIA` keys on laptops!), and bridge legacy CLIs using `aws configure export-credentials --format env` or `aws-vault`.

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — Token Expiration (`ExpiredToken` Error):** Temporary STS tokens expire (typically after 1–12 hours). If Terraform/Packer throws `ExpiredToken` later, just re-run `aws login` (if needed) + `eval "$(aws configure export-credentials --format env)"`.
* **Gotcha 2 — Never Forget Quotes Around `"$(...)"`:** Keeps newlines and special characters intact when `eval` evaluates the exports.

---

## Q4: Why do production engineers run `git status --short` immediately after creating `.tfvars` or `.env` files, and what happens if you accidentally commit a file once before adding it to `.gitignore`?

### Short Summary

**`git status --short`** performs a 1-second safety check confirming `.gitignore` actually matched and hid secret/local files (`terraform.tfvars`, `.env`) before you ever run `git add .`. Crucially, **`.gitignore` only ignores *untracked* files** — if a secret file was committed even once earlier, adding it to `.gitignore` later does **not** stop Git from tracking future edits or remove it from Git history!

---

### Detailed Explanation

#### 1. Easy Mental Model: Checking the Metal Detector Before Walking Out the Door

* Running `git status --short` after `cp terraform.tfvars.example terraform.tfvars` proves your `*.tfvars` + `!terraform.tfvars.example` negation rule works before a careless `git add -A` could push local credentials to GitHub!

#### 2. How `.gitignore` Works Under the Hood

* Git checks `.gitignore` patterns (top-to-bottom, latest matching rule wins) **only for files not already in Git's index**.
* Your clean output (`Refresh index: 100% (487/487), done.` with **no** `?? infra/terraform.tfvars` line) proves `terraform.tfvars` is safely ignored!

#### 3. Explaining What You Observed

| Check | Output | Meaning |
|---|---|---|
| **`git status --short`** | No `terraform.tfvars` listed | `infra/.gitignore` matched `*.tfvars` and hid `terraform.tfvars` 100%. |

#### 4. How It Is Used in Real-World Production

* Companies pair `.gitignore` with **pre-commit secret scanners (`gitleaks`, `trufflehog`)** and **GitHub Push Protection** to block commits containing `AKIA`, `ASIA`, private keys, or `*.tfstate` automatically before reaching GitHub.

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — Committing `.tfvars` Once Before Updating `.gitignore`:**
  * You must untrack it with **`git rm --cached terraform.tfvars`**, rewrite history (`git filter-repo` if already pushed), **and immediately rotate every secret that was inside that commit**!
