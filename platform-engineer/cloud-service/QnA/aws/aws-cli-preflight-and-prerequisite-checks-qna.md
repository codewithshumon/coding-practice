# AWS CLI Pre-Flight & Prerequisite Check Commands Q&A

**Provider:** AWS CLI v2 (`STS`, `Configure`, `ACM`, `CodeConnections`, `EC2`)  
**Topic:** `aws sts get-caller-identity`, `aws configure get region`, `aws acm list-certificates`, `aws codeconnections list-connections`, and `aws ec2 describe-images --owners self`

---

## Q1: What does `aws sts get-caller-identity` do, why does `aws login` show an `assumed-role` ARN instead of an IAM user ARN, and why do production engineers always run it before Terraform?

### Short Summary

**`aws sts get-caller-identity`** calls AWS Security Token Service (`STS`) to return your active **Account ID**, **User/Session ID**, and **IAM ARN**. It works with **zero extra IAM permissions** and costs **`$0.00`**.

When you authenticate via AWS CLI v2's browser-based **`aws login`**, AWS issues temporary short-lived STS credentials (`arn:aws:sts::043699392309:assumed-role/AccountFullAccessRole/...`) rather than permanent static IAM User keys (`AKIA...`). Production engineers always run it first so Terraform never deploys into the wrong AWS account!

---

### Detailed Explanation

#### 1. Easy Mental Model: Checking Your ID Badge Before Unlocking Doors

* Running `terraform apply` without checking `sts get-caller-identity` is like walking into a building with 5 identical keys (`dev`, `staging`, `prod`, personal, client) without looking at which badge you tapped. One wrong terminal env var (`AWS_PROFILE`) could accidentally modify production instead of sandbox!

#### 2. How It Works Under the Hood

1. AWS CLI reads your active credential source (`AWS_ACCESS_KEY_ID` env var → `aws login` cache → `~/.aws/credentials` / SSO).
2. Sends a signed HTTPS `GetCallerIdentity` request to AWS STS (`sts.amazonaws.com` — cannot be denied by normal IAM policies).
3. Returns `"UserId"`, `"Account"`, and `"Arn"`.

#### 3. Explaining What You Observed

| Field | Your Output | Meaning |
|---|---|---|
| **`Account`** | `"043699392309"` | Exact AWS Account ID targeted by CLI and Terraform. |
| **`Arn`** | `arn:aws:sts::043699392309:assumed-role/AccountFullAccessRole/...` | Temporary browser-authenticated STS role session (`aws login`), safer than static long-lived `AKIA` keys. |
| **`UserId`** | `AROA...:<session-id>` | Unique role ID (`AROA` = Assumed Role) + session UUID. |

#### 4. How It Is Used in Real-World Production

* **CI/CD Guardrails:** GitHub Actions and CodeBuild scripts print `aws sts get-caller-identity` at the top of every deploy log for security audit trails.
* **Shell Prompts:** Engineers show `(prod)` / `(dev)` AWS profile badges in Zsh/Bash prompts to avoid deploying to the wrong environment.

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — Older Tools Reading `aws login`:** Some older third-party SDKs/CLIs expect `AWS_ACCESS_KEY_ID` + `AWS_SESSION_TOKEN` env vars; run `eval "$(aws configure export-credentials --format env)"` whenever a tool doesn't natively understand `aws login` sessions.
* **Gotcha 2 — `GetCallerIdentity` Cannot Be Blocked by Standard IAM:** Even an IAM user with zero attached policies can run `aws sts get-caller-identity` unless explicitly blocked by an AWS Organizations SCP.

---

## Q2: How does `aws configure get region` work locally, what is AWS CLI's region precedence order, and what breaks when AWS CLI and Terraform point to different regions?

### Short Summary

**`aws configure get region`** reads the `region` setting saved in **`~/.aws/config`** locally (zero AWS API calls, `$0.00`). If your CLI checks `us-east-1` while Terraform deploys to `us-east-2` (`var.aws_region`), your CLI commands look at an empty region and miss your live VPC, ACM certs, or ASGs!

---

### Detailed Explanation

#### 1. Easy Mental Model: Which Regional Warehouse Counter You Walked Up To

* AWS isolates regional services (`VPC`, `EC2`, `RDS`, `ACM`, `CodeConnections`) completely per region. Even if `voiceseek-prod-vpc` exists in Ohio (`us-east-2`), asking N. Virginia (`us-east-1`) shows **zero** resources!

#### 2. How Region Precedence Works Under the Hood (Highest → Lowest)

1. **`--region <value>` CLI flag** (e.g. `--region us-east-2`) — *always wins!*
2. **`AWS_REGION` / `AWS_DEFAULT_REGION` environment variable**
3. **`region` inside `~/.aws/config`** (what `aws configure get region` prints)

#### 3. Explaining What You Observed

| Check | Your Output | Meaning |
|---|---|---|
| **`aws configure get region`** | `us-east-2` | Default CLI region matches Ohio (`us-east-2`) and Terraform's `var.aws_region`. |

#### 4. How It Is Used in Real-World Production

* Production runbooks explicitly pass **`--region us-east-2`** on destructive/lookup commands anyway so a developer's local `AWS_DEFAULT_REGION` env var can never hit the wrong region.

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — Exception Services in `us-east-1`:** CloudFront ACM certificates and CloudWatch Billing metrics strictly live in **`us-east-1`**, even when your entire app runs in `us-east-2` (why `providers.tf` has `alias = "us_east_1"`).

---

## Q3: What does `aws acm list-certificates --region us-east-2 --output table` inspect, what do fields like `InUse`, `ExportOption`, and `RenewalEligibility` mean, and why is an unused ACM certificate `$0.00`?

### Short Summary

**`aws acm list-certificates --region us-east-2 --output table`** queries AWS Certificate Manager in Ohio and prints your SSL/TLS certs as an ASCII table. **Public ACM certificates used with ALB or CloudFront cost `$0.00`**, whether attached (`InUse: True`) or sitting idle (`InUse: False`).

---

### Detailed Explanation

#### 1. Easy Mental Model: Checking Your Pre-Printed SSL Passport Before Building the Airport

* Your ALB HTTPS:443 listener requires a validated SSL certificate (`var.acm_certificate_arn`) before Terraform can attach it. Confirming the `shumon.site` certificate is still there saves you from waiting on Namecheap DNS validation again!

#### 2. How It Works Under the Hood

* `acm list-certificates` calls ACM's regional inventory (`--region us-east-2`).
* `--output table` converts raw JSON output into structured columns (other options: `json`, `text`, `yaml`).

#### 3. Explaining What You Observed

| Field | Your Output | Meaning |
|---|---|---|
| **`CertificateArn`** | `arn:aws:acm:us-east-2:043699392309:certificate/e6fc8712-...` | Exact ARN ready for `acm_certificate_arn` in `terraform.tfvars`! |
| **`DomainName`** | `shumon.site` (covers `*.shumon.site`) | Matches `voiceseek.shumon.site`. |
| **`InUse`** | `False` | Currently not attached to any ALB (because EC2 stack was torn down — costs `$0.00`). |
| **`ExportOption`** | `DISABLED` | AWS holds the private key securely inside ACM; cannot be exported to external servers. |
| **`RenewalEligibility`** | `INELIGIBLE` | Normal when `InUse` is `False` — AWS auto-renews DNS-validated certs once attached to an ALB (`InUse: True`). |

#### 4. How It Is Used in Real-World Production

* Teams keep DNS-validated ACM certs managed centrally (or in a persistent DNS Terraform module) so teardown of compute/ALB stacks doesn't force new DNS validation records on every redeploy.

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — Regional ACM Rule:** An `us-east-1` ACM cert **cannot** attach to an `us-east-2` ALB — `--region us-east-2` must match the ALB's region!

---

## Q4: What does `aws codeconnections list-connections --region us-east-2 --output table` check, what is the difference between `AVAILABLE` vs `PENDING` connections, and why must you pick the `AVAILABLE` ARN for Terraform?

### Short Summary

**`aws codeconnections list-connections`** lists third-party Git provider links (GitHub, GitLab, Bitbucket) in AWS CodeConnections. Only a connection with **`ConnectionStatus = AVAILABLE`** has completed browser OAuth authorization — passing a `PENDING` ARN causes `aws_codepipeline` to fail immediately!

---

### Detailed Explanation

#### 1. Easy Mental Model: Active Keycard vs Half-Filled Application Form

* Clicking **Create connection** without finishing the GitHub browser OAuth prompt leaves a dead **`PENDING`** stub in AWS. Only the **`AVAILABLE`** connection actually has permission to pull `acoscale/voiceseek`.

#### 2. How It Works Under the Hood

* Queries `codeconnections:ListConnections` in `us-east-2` (replacing the older `codestar-connections` namespace — both namespaces work on AWS backend, which is why our IAM policy allows both `codestar-connections:UseConnection` and `codeconnections:UseConnection`).

#### 3. Explaining What You Observed

| Field | Your Output | Meaning |
|---|---|---|
| **Usable Connection** | `c59a3675-249b-4e79-9e25-d07c1c5dbbbe` (`AVAILABLE`, `GitHub`) | Ready for `github_connection_arn` in `terraform.tfvars`! |
| **4 Extra Rows** | `PENDING` connections named `voiceseek-github-conn` | Half-completed retry stubs from earlier setup (`$0.00`, safe to ignore or delete). |

#### 4. How It Is Used in Real-World Production

* Organizations authorize **one** AWS CodeConnections GitHub App link per AWS account (scoped only to approved repositories) and reference its ARN via SSM or `terraform.tfvars`.

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — AWS CLI v1 Missing `codeconnections`:** `apt install awscli` (v1) fails with `Invalid choice: 'codeconnections'` — always install **AWS CLI v2** (`2.x`).

---

## Q5: Why is `--owners self` critical in `aws ec2 describe-images --owners self --region us-east-2 --output table`, what does an empty table mean after teardown, and how does `describe-images` feed into `golden_ami_id`?

### Short Summary

**`aws ec2 describe-images --owners self`** filters Amazon Machine Images (AMIs) down **strictly to private AMIs owned by your AWS Account (`043699392309`)**. Without `--owners self`, AWS attempts to query hundreds of thousands of public marketplace/community AMIs — taking minutes and dumping gigabytes of output!

An empty `| DescribeImages |` output confirms your Step 10 teardown cleanly deregistered your previous Golden AMI (`ami-096aab03fcd2eeab9`), meaning we must rebuild a Golden AMI (Mini-Step `1.4`) before launching EC2 Launch Templates in `alb-asg.tf`.

---

### Detailed Explanation

#### 1. Easy Mental Model: Searching Your Private Garage Instead of Every Car Dealership on Earth

* Public AWS EC2 hosts hundreds of thousands of Linux/Windows images. **`--owners self`** tells AWS: *"Show ONLY custom Golden AMIs built inside account `043699392309`."*

#### 2. How It Works Under the Hood

* Sends `ec2:DescribeImages` filtered server-side by `Owner = self` in `us-east-2`.
* Supports additional filters like `--filters "Name=name,Values=voiceseek-prod-base-*"` and sorting by `CreationDate` in CI pipelines to grab the newest Golden AMI automatically.

#### 3. Explaining What You Observed

| Check | Your Output | Meaning |
|---|---|---|
| **`describe-images --owners self`** | Empty `\| DescribeImages \|` | Zero custom AMIs currently stored in `us-east-2` (`$0.00` EBS snapshot storage). |
| **Impact on `terraform.tfvars`** | `golden_ami_id` missing | Must build a fresh Golden AMI in Mini-Step `1.4` before creating `aws_launch_template.tiers`! |

#### 4. How It Is Used in Real-World Production

* Instead of hardcoding `ami-096aab03fcd2eeab9` in `.tfvars`, production pipelines either publish the latest Packer AMI ID into **SSM Parameter Store** (`/voiceseek/prod/golden-ami-id`) or look it up dynamically with Terraform's **`data "aws_ami"`** (`owners = ["self"]`, `most_recent = true`).

### Common Gotchas & Interview Takeaways

* **Gotcha 1 — Forgetting `--owners self`:** Calling `aws ec2 describe-images` without `--owners` or `--image-ids` can hang or get throttled returning the entire global public AMI catalog.
* **Gotcha 2 — AMIs vs Snapshots Billing:** Deregistering an AMI removes the AMI entry (`$0`), **but you must also delete its backing EBS snapshot (`ec2 delete-snapshot`)** to stop the `~$0.05/GB/mo` snapshot storage bill!
