# Push VoiceSeek EKS to AWS Using Terraform (`push-aws/` Complete Walkthrough)

Use these step folders **in exact order** whenever launching the entire VoiceSeek EKS + Jenkins stack into a fresh/empty AWS account using `eks-infra/*.tf`.

> **Cost Summary:**
> - `step-01`, `step-02`, and `step-03/01-run-terraform-plan.md` = **`$0.00`**
> - `step-03/02-run-terraform-apply.md` through `step-06` (running live) = **pay-per-hour** (EKS `$0.10/hr` + NAT GW `$0.045/hr` + `2 × c7i-flex.large` + RDS/Valkey/ALB minus AWS Free Plan credits)
> - `step-07` (clean Kubernetes Ingress/PVC removal + `terraform destroy`) = returns your account to **`$0.00/hr`**

---

## Step-by-Step Folder Map

| Step Folder | Purpose | Mini-Step Files |
|---|---|---|
| [`step-01-prerequisites/`](./step-01-prerequisites/) | Verify AWS/K8s CLI tools, reusable ACM cert `*.shumon.site` & fresh GitHub PAT | `01` → `03` |
| [`step-02-configure-tfvars/`](./step-02-configure-tfvars/) | Copy `terraform.tfvars.example` → `terraform.tfvars` & set feature toggles / optional DB password | `01` → `02` |
| [`step-03-plan-and-apply/`](./step-03-plan-and-apply/) | Preview (`terraform plan`), provision (`terraform apply`), and inspect `outputs.tf` | `01` → `03` |
| [`step-04-post-apply-kubeconfig-and-secrets/`](./step-04-post-apply-kubeconfig-and-secrets/) | Update `kubeconfig`, verify nodes/add-ons/ESO/Karpenter, optionally add real telephony keys | `01` → `02` |
| [`step-05-jenkins-setup-build-and-init-db/`](./step-05-jenkins-setup-build-and-init-db/) | Secure Jenkins, configure `github-voiceseek` & job, run BuildKit pipeline, run `prisma db push` | `01` → `03` |
| [`step-06-dns-cutover-and-verify/`](./step-06-dns-cutover-and-verify/) | Point Namecheap `CNAME` to shared ALB + verify live HTTPS `/health`, frontend & optional stacks | `01` → `02` |
| [`step-07-teardown-cost-control/`](./step-07-teardown-cost-control/) | Delete Ingress/PVC first, run `terraform destroy`, verify `$0.00/hr` sweep | `01` |
