# AWS CLI `credential_process`, `AWS_PROFILE` & STS Token Refresh Q&A

**Tools:** AWS CLI v2 (`aws login`, `export-credentials`, `configure set`), Terraform (`v1.10.5`), Packer (`v1.11.2`)  
**Topic:** `unset AWS_*`, Refreshing `aws login`, `aws configure set credential_process`, `export AWS_PROFILE=terraform`, and Solving `ExpiredToken` on Long `terraform apply` Runs

---

## Q1: Why did `eval "$(aws configure export-credentials --format env)"` cause `ExpiredToken` after 15–60 minutes, and what does `unset AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY AWS_SESSION_TOKEN AWS_CREDENTIAL_EXPIRATION` fix?

### Short Summary

Running `eval "$(aws configure export-credentials --format env)"` freezes a single short-lived **`15`-minute** STS `AWS_ACCESS_KEY_ID` + `AWS_SESSION_TOKEN` directly into your shell environment variables. Because AWS SDKs and CLIs check **`AWS_*` environment variables BEFORE `~/.aws/config` or `aws login` cache**, once that frozen token expires, **every AWS CLI and Terraform command keeps failing with `ExpiredToken`** even if you run `aws login` again — until you explicitly clear them with **`unset`**!

---

### Detailed Explanation

#### 1. Easy Mental Model: Pinning a 15-Minute Visitor Sticker Over Your Permanent Badge

* Exporting `AWS_SESSION_TOKEN` into shell RAM is like taping a visitor pass with *"Expires 22:45"* on top of your ID card. Even after you renew your ID card at the front desk (`aws login`), the security guard (`aws` CLI / Terraform) reads the expired sticker taped on top first!
* Running **`unset`** peels off the expired sticker so AWS CLI looks at your freshly renewed `~/.aws/login/cache` again.

#### 2. How Credential Resolution Order Works Under the Hood (Highest → Lowest)

1. **`AWS_ACCESS_KEY_ID` / `AWS_SECRET_ACCESS_KEY` / `AWS_SESSION_TOKEN` env vars** *(highest — freezes one static token!)*
2. **`AWS_PROFILE`** → **`~/.aws/config`** (`credential_process`, `sso_session`, `login_session`)
3. **`default` profile** in `~/.aws/config` & `~/.aws/credentials`

#### 3. Explaining What You Ran

| Command | Action | Result |
|---|---|---|
| `unset AWS_ACCESS_KEY_ID ...` | Deletes frozen `AWS_*` env vars from shell RAM | Allows AWS CLI & Terraform to read fresh profiles instead of expired tokens. |
| `aws login` | Re-authenticates browser OAuth session | Issues a brand-new 1-hour session in `~/.aws/login/cache`. |

#### 4. How It Is Used in Real-World Production

* Production engineers avoid exporting long-lived `AWS_SESSION_TOKEN` env vars in interactive shells and instead switch environments safely via **`AWS_PROFILE`** (`prod-readonly`, `staging`, `terraform`).

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — Re-running `aws login` Without `unset`:** Even after signing in again in Chrome, `aws kms` or `terraform` still throws `ExpiredToken` if old `AWS_SESSION_TOKEN` env vars remain exported in your terminal!

---

## Q2: What do `aws configure set region us-east-2 --profile terraform` and `aws configure set credential_process "aws configure export-credentials --profile default" --profile terraform` do?

### Short Summary

Those two commands create a named **`[profile terraform]`** inside **`~/.aws/config`** whose **`credential_process`** tells Terraform, Packer, and the AWS SDK: *"Whenever you need AWS credentials (or whenever a 15-minute STS token is about to expire!), execute `aws configure export-credentials --profile default` on the spot to get a fresh token."*

This gives older HashiCorp SDKs (`Terraform 1.10`, `Packer 1.11`) automatic **just-in-time STS token refresh** across the full 1-hour `aws login` session — with **zero static IAM Access Keys**!

---

### Detailed Explanation

#### 1. Easy Mental Model: An On-Demand Token Vending Machine Inside `~/.aws/config`

* Static `eval --format env` gives Terraform **one 15-minute cup of coffee** — if RDS creation takes 16 minutes, Terraform runs out at minute 15!
* `credential_process` puts a **fresh coffee button** in `~/.aws/config`: every time Terraform's AWS Go SDK needs credentials, it presses the button, runs `aws configure export-credentials --profile default` (`--format process` JSON), and gets a fresh 15-minute token automatically!

#### 2. How `credential_process` Works Under the Hood

1. AWS CLI writes to `~/.aws/config`:
   ```ini
   [profile terraform]
   region = us-east-2
   credential_process = aws configure export-credentials --profile default
   ```
2. Terraform reads `AWS_PROFILE=terraform`, executes that command silently in the background, and parses JSON (`AccessKeyId`, `SecretAccessKey`, `SessionToken`, `Expiration`).
3. When `Expiration` approaches during a long `terraform apply` (like 15-min RDS + ElastiCache builds), Terraform's SDK automatically re-invokes `credential_process` and refreshes seamlessly!

#### 3. Explaining What You Ran

| Flag / Setting | Purpose | Benefit |
|---|---|---|
| **`--profile terraform`** | Creates an isolated named profile in `~/.aws/config` | Keeps `[default]` `login_session` intact (preventing infinite recursion!). |
| **`region = us-east-2`** | Pins Ohio on the `terraform` profile | Guarantees Terraform & CLI calls under `AWS_PROFILE=terraform` always hit Ohio. |
| **`credential_process`** | Calls `--profile default` (`export-credentials` JSON) | Auto-refreshes 15-min STS tokens dynamically without static `AKIA` keys. |

#### 4. How It Is Used in Real-World Production

* **Enterprise AWS SSO / YubiKey / Okta Workflows:** Companies use `credential_process` with tools like `aws-vault`, `granted`, or `aws configure export-credentials` so hardware-MFA / SSO sessions power Terraform, `kubectl`, and Packer cleanly.

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — Pointing `credential_process` at the SAME Profile Name:** Putting `credential_process = aws ... --profile terraform` inside `[profile terraform]` creates an infinite loop! Always use a separate profile (`terraform` reading `default`).

---

## Q3: What does `export AWS_PROFILE=terraform` do, and how does it work together with `aws kms delete-alias` and `terraform import`?

### Short Summary

**`export AWS_PROFILE=terraform`** tells every AWS-aware command in your terminal (`aws`, `terraform`, `packer`) to use **`[profile terraform]`** in `~/.aws/config` instead of `[default]`. With auto-refreshing credentials active, **`aws kms delete-alias`** cleanly detached the leftover `alias/voiceseek-prod-kms` label from your Step 10 pending-deletion key (`$0.00`), and all 4 **`terraform import`** commands recorded your existing SNS Topic, Policy, Email Subscription, and Monthly Budget inside `terraform.tfstate` (`Import successful!`).

---

### Detailed Explanation

#### 1. Easy Mental Model: Switching Your Default Driver Profile for the Whole Terminal

* Without `export AWS_PROFILE=terraform`, Terraform tries `[default]` (which only has `login_session` and fails/expires) unless you pass `-var` or env keys. Exporting `AWS_PROFILE=terraform` switches **all** tools in that terminal tab onto the auto-refreshing `credential_process` profile in 1 line!

#### 2. How It Works Under the Hood

1. `export AWS_PROFILE=terraform` sets the profile selector for both `aws` CLI and Terraform's `aws` provider.
2. `aws kms delete-alias --alias-name alias/voiceseek-prod-kms --region us-east-2` removes only the alias pointer from `2c0f4c51-...` (`PendingDeletion`, `$0.00/mo`).
3. Each `terraform import` fetches live AWS state using `AWS_PROFILE=terraform` and merges the resource into `terraform.tfstate`.

#### 3. Explaining Everything That Succeeded

| Step | Output Observed | State Result |
|---|---|---|
| **`export AWS_PROFILE=terraform`** | `aws sts get-caller-identity` → `043699392309` | Both CLI & Terraform using auto-refreshing credentials. |
| **`aws kms delete-alias`** | Exit `0` (silent success) | `alias/voiceseek-prod-kms` freed for new CMK in `iam-kms-secrets.tf`. |
| **`terraform import` (×4)** | `Import successful!` × 4 | `voiceseek-billing-alerts` + `voiceseek-monthly-budget` now tracked by Terraform! |

#### 4. How It Is Used in Real-World Production

* Platform engineers switch profiles explicitly (`export AWS_PROFILE=prod-admin` vs `dev-admin`) and keep a shell prompt indicator showing the active `AWS_PROFILE` to prevent human error.

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — Always Pass `--profile default` When Refreshing `aws login`:** If `export AWS_PROFILE=terraform` is active in your terminal, running plain `aws login` without `--profile default` would try logging into `[profile terraform]` instead of refreshing `[default]` (`credential_process` pulls from `--profile default`)!

---

## Q4: Why did `aws kms delete-alias` and the 4 `terraform import` commands cost `$0.00` while fixing future `terraform apply` conflicts?

### Short Summary

Deleting a KMS alias (`delete-alias`) only removes a human-readable pointer (`$0.00`), and **`terraform import`** only reads existing AWS metadata (`Describe`/`Get`) into local `terraform.tfstate` (`$0.00`). Together, they resolved both pre-existing AWS account collisions (`alias/voiceseek-prod-kms` and `voiceseek-billing-alerts` / `voiceseek-monthly-budget`) **before** running `terraform plan` or creating a single billable resource!

---

### Detailed Explanation

#### 1. Easy Mental Model: Clearing Name Collisions & Checking Inventory Before Construction

* Rather than running `terraform apply`, hitting `AlreadyExists` half-way through, and cleaning up half-built resources, checking `list-aliases` + `describe-budgets` + importing beforehand catches 100% of collisions at `$0.00`!

#### 2. How It Works Under the Hood

* `aws kms delete-alias` deletes only `alias/voiceseek-prod-kms` → `2c0f4c51-...` link.
* `terraform import` populates `terraform.tfstate` with:
  * `aws_sns_topic.billing_alerts`
  * `aws_sns_topic_policy.billing_alerts`
  * `aws_sns_topic_subscription.billing_email`
  * `aws_budgets_budget.monthly` (which `terraform plan` will show updating cleanly from `$100.0` → `$10.00`!).

#### 3. Explaining Cost & Safety Impact

| Operation | AWS API Call Type | Cost |
|---|---|---|
| `aws kms delete-alias` | Metadata alias unlink | `$0.00` |
| `terraform import` (×4) | Read-only `Get`/`Describe` → local `terraform.tfstate` | `$0.00` |

#### 4. How It Is Used in Real-World Production

* **Pre-Apply State Hygiene:** Before running `terraform apply` in an account that previously had manual resources, engineers always verify global/account-unique names (S3 buckets, IAM roles, KMS aliases, Budgets) and `import` persistent FinOps/DNS resources into state first.

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — Deleting Old Alias vs Recovering Old Key:** Because nothing in AWS currently depends on the old Step 10 `PendingDeletion` key (`2c0f4c51-...`), deleting its alias lets Terraform manage a brand-new CMK cleanly (`create` on `apply`, `schedule deletion` on `destroy`).

---

## Q5: How long does an `aws login` session actually last, why did Packer work past `1` hour, and why do we run `aws login --profile default`?

### Short Summary

With **`[profile terraform]` (`credential_process`)**, an `aws login` session **already lasts up to `12` hours by default**! Behind the scenes, AWS rotates short-lived **15-minute** STS tokens automatically via a refresh token (`~/.aws/login/cache`). Earlier `ExpiredToken` errors happened **only** when `eval "$(aws configure export-credentials --format env)"` froze a single 15-minute token — whereas with `credential_process`, your `20m 43s` Packer build ran past the 1-hour mark without ever expiring!

---

### Detailed Explanation

#### 1. Comparing Token Layers Inside `aws login`

| Token / Session Layer | Lifetime | Who Refreshes It? |
|---|---|---|
| **Short-Lived STS Credentials** | **`15` minutes** | Automatically rotated by AWS CLI / `credential_process`! |
| **IAM Role `MaxSessionDuration`** | Configurable `15 min` – **`12 hours`** | IAM Role setting (for assumed roles). |
| **Outer `aws login` OAuth Session** | **`12 hours`** default (admin-configurable up to 90 days via Sign-In Duration settings; Root console max `12h`) | You run **`aws login --profile default`** when the outer session eventually expires. |

#### 2. Why Always Run `aws login --profile default` (Not Plain `aws login`)

1. Because **`export AWS_PROFILE=terraform`** is active in your shell, `[profile terraform]` runs `aws configure export-credentials --profile default`.
2. Running plain `aws login` without `--profile default` tries to overwrite `[profile terraform]` instead of refreshing `[default]`'s `login_session`!
3. Specifying **`aws login --profile default`** renews the `[default]` refresh token cleanly for both `default` and `terraform`.
