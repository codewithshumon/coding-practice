# EKS Step 11 — Mini-Step 11.3: Phase 3 — Rebuild Everything with Terraform IaC (`eks-infra/`)

**Phase:** **3 (Full Terraform IaC Rebuild One by One!)** | **Folder:** `eks/step-11-upgrades-dr-terraform-and-teardown/`  
**Cost:** `$0.00` while writing/validating `.tf` files locally → pay-per-hour only during live `terraform apply` verification → `terraform destroy` back to `$0.00/hr`!  
**Previous:** [`02-complete-eks-teardown-cost-control.md`](./02-complete-eks-teardown-cost-control.md)

---

## 1. Exact Build Sequence (Synced in Both `voiceseek/eks-infra/` & `eks/infra/`)

| Step | `.tf` Files | What Terraform Provisions |
|---|---|---|
| **T1** | `.gitignore`, `versions.tf`, `providers.tf`, `variables.tf`, `terraform.tfvars.example` | Terraform `>= 1.10`, AWS + Kubernetes + Helm providers, `default_tags`, variables |
| **T2** | `vpc.tf` | `10.10.0.0/16` VPC, `9` `for_each` subnets (`/19` private!), mandatory EKS & Karpenter tags, IGW, NAT GW, S3 Gateway Endpoint |
| **T3** | `iam-kms-ecr.tf` | KMS CMK (`alias/voiceseek-eks-kms`), Cluster & Node IAM roles, `5` Pod Identity roles, `3` immutable ECR repos + lifecycle policies |
| **T4** | `eks-cluster.tf` | EKS Control Plane (`Standard support`, `EKS API` Access Entries, KMS `etcd`), managed add-ons (`vpc-cni`, `coredns`, `kube-proxy`, `pod-identity-agent`, `ebs-csi-driver`), `system-ng` |
| **T5** | `storage-data.tf` | Media S3 bucket, RDS PostgreSQL 16 (Free Plan safe `backup_retention_period = 0`), ElastiCache Valkey `8.0`, `4` Secrets Manager containers |
| **T6** | `addons-jenkins-helm.tf` | Helm releases: **Karpenter**, **AWS Load Balancer Controller**, **External Secrets Operator**, **Jenkins** (`jenkins/jenkins` + `gp3` PVC + Pod Identity!), optional **ArgoCD** & **Prometheus/Grafana** |
| **T7** | `outputs.tf` & Live Apply | `cluster_name`, `ecr_urls`, `rds_endpoint`, `valkey_endpoint`, `kubeconfig_cmd`, `terraform fmt -check && terraform validate` → live `terraform apply` → Jenkins builds & deploys VoiceSeek → **`terraform destroy`** (`$0.00/hr`)! |

---

## 2. Why Rebuild via Terraform After Console?
* **Phase 1 (Console + CLI)** builds deep visual intuition for every single field, tag, trust policy, and error message.
* **Phase 3 (Terraform)** turns that knowledge into **repeatable, reviewable, single-command Infrastructure-as-Code** — the exact workflow real enterprise platform teams run in production!
