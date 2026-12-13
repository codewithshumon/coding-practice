# VoiceSeek EC2 Terraform — Step-by-Step Instructions (`instructions/`)

Every Terraform file (`T1`–`T7`) is broken down into **step folders** and **mini-step files** explaining **what to write/run**, **why we configure it that way**, and **what happens afterward**.

* **Combined Master Blueprint:** [`voiceseek-ec2-complete-terraform-guide.md`](./voiceseek-ec2-complete-terraform-guide.md)
* **Deploy Live to AWS Guide:** [`../push-aws/README.md`](../push-aws/README.md)

---

## Step Folder Map (`T1`–`T7`)

| Step Folder | Terraform File(s) | Mini-Steps | Focus |
|---|---|---|---|
| [`step-01-scaffold-providers-and-variables/`](./step-01-scaffold-providers-and-variables/) | `.gitignore`, `versions.tf`, `providers.tf`, `variables.tf`, `terraform.tfvars.example` | `01` → `04` | Git safety, provider pinning, S3 remote state template, `default_tags`, typed variables |
| [`step-02-vpc-and-endpoints/`](./step-02-vpc-and-endpoints/) | `vpc.tf` | `01` → `04` | 3-tier VPC, 9 `for_each` subnets, NAT GW, 3 RTs, S3 + 6 PrivateLink endpoints, Parquet Flow Logs |
| [`step-03-security-waf-and-cli-check/`](./step-03-security-waf-and-cli-check/) | `security-waf.tf` + CLI check | `01` → `04` | 8 chained SGs (zero SSH), stateless Data NACL, WAFv2 `/webhooks/` exclusion, `fmt`/`init`/`validate` |
| [`step-04-iam-kms-and-secrets/`](./step-04-iam-kms-and-secrets/) | `iam-kms-secrets.tf` | `01` → `03` | KMS CMK + ASG grant, 3 EC2 Roles & Instance Profiles, Secrets containers, SSM parameters |
| [`step-05-storage-and-managed-data/`](./step-05-storage-and-managed-data/) | `storage-data.tf` | `01` → `03` | 2 KMS S3 buckets, RDS PostgreSQL 16 + DB secret, ElastiCache Valkey 8.0 + `/redis-url` SSM |
| [`step-06-alb-launch-templates-and-asg/`](./step-06-alb-launch-templates-and-asg/) | `alb-asg.tf` | `01` → `03` | 3 TGs, Internal + Public ALBs, TLS path routing, Launch Templates (IMDSv2) & ASGs |
| [`step-07-cicd-budget-and-outputs/`](./step-07-cicd-budget-and-outputs/) | `ci-cd-budget.tf`, `outputs.tf` | `01` → `03` | CodeBuild (`build`/`deploy`), CodePipeline V2, SNS + Monthly Budget, `outputs.tf`, final validate |
