# Push VoiceSeek to AWS Using Terraform (`push-aws/` Complete Walkthrough)

Use these step folders **in exact order** whenever launching the entire VoiceSeek EC2 stack into a fresh/empty AWS account using `/infra/*.tf`.

> **Cost Summary:**
> - `step-01` (except temporary AMI bake), `step-02`, and `step-03/01-run-terraform-plan.md` = **`$0.00`**
> - `step-03/02-run-terraform-apply.md` through `step-06` (running live) = **`~$1.50–$2.00/day`** (minus AWS Free Tier credits)
> - `step-07` (`terraform destroy`) = returns your account to **`$0.00/hr`**

---

## Step-by-Step Folder Map

| Step Folder | Purpose | Mini-Step Files |
|---|---|---|
| [`step-01-prerequisites/`](./step-01-prerequisites/) | Verify CLI & prepare the 3 external AWS prerequisites (`ACM Cert`, `GitHub Connection`, `Golden AMI`) | `01` → `04` |
| [`step-02-configure-tfvars/`](./step-02-configure-tfvars/) | Create local `terraform.tfvars` & export `TF_VAR_db_password` safely in RAM | `01` → `02` |
| [`step-03-plan-and-apply/`](./step-03-plan-and-apply/) | Preview (`terraform plan`), provision (`terraform apply`), and inspect `outputs.tf` | `01` → `03` |
| [`step-04-post-apply-secrets-and-alerts/`](./step-04-post-apply-secrets-and-alerts/) | Confirm SNS billing email + inject `jwt` & `telephony` secrets into Secrets Manager | `01` → `02` |
| [`step-05-build-bundles-and-init-db/`](./step-05-build-bundles-and-init-db/) | Trigger CodePipeline build/deploy to fill S3 + run `prisma db push` via SSM | `01` → `02` |
| [`step-06-dns-cutover-and-verify/`](./step-06-dns-cutover-and-verify/) | Point Namecheap CNAME to Public ALB + verify live HTTPS & `/health` | `01` → `02` |
| [`step-07-teardown-cost-control/`](./step-07-teardown-cost-control/) | Empty S3 buckets + run `terraform destroy` to return to `$0.00/hr` | `01` |
