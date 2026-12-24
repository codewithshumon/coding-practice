# VoiceSeek EKS Terraform — Step-by-Step Instructions (`instructions/`)

Every Terraform file (`T1`–`T7`) is broken down into **step folders** and **mini-step files** explaining **what to write/run**, **why we configure it that way**, and **what happens afterward**.

* **Combined Master Blueprint:** [`voiceseek-eks-complete-terraform-guide.md`](./voiceseek-eks-complete-terraform-guide.md)
* **Deploy Live to AWS Guide:** [`../push-aws/README.md`](../push-aws/README.md)

---

## Step Folder Map (`T1`–`T7`)

| Step Folder | Terraform File(s) | Mini-Steps | Focus |
|---|---|---|---|
| [`step-01-scaffold-providers-and-variables/`](./step-01-scaffold-providers-and-variables/) | `.gitignore`, `versions.tf`, `providers.tf`, `variables.tf`, `terraform.tfvars.example` | `01` → `04` | Git safety, provider pinning (`aws`, `kubernetes`, `helm`, `random`, `http`), `exec` token auth, Free-Plan safe vars & feature toggles |
| [`step-02-vpc-and-subnets/`](./step-02-vpc-and-subnets/) | `vpc.tf` | `01` → `03` | `10.10.0.0/16` VPC, 9 `for_each` subnets with mandatory EKS/ALB/Karpenter tags, IGW/NAT/RTs, S3 Gateway Endpoint & optional Flow Logs |
| [`step-03-iam-kms-and-ecr/`](./step-03-iam-kms-and-ecr/) | `iam-kms-ecr.tf` | `01` → `03` | KMS CMK (`alias/voiceseek-eks-kms`), Cluster & Node IAM roles, Pod Identity roles (incl. `VoiceSeekEBSCsiKMSPolicy`), 3 immutable ECR repos |
| [`step-04-eks-control-plane-and-nodes/`](./step-04-eks-control-plane-and-nodes/) | `eks-cluster.tf` | `01` → `03` | EKS `1.37` control plane (`EKS API` Access Entries + KMS `etcd`), 6 managed add-ons, `system-ng-x86` (`c7i-flex.large`) |
| [`step-05-storage-and-managed-data/`](./step-05-storage-and-managed-data/) | `storage-data.tf` | `01` → `03` | KMS S3 media bucket, Data SG, RDS PostgreSQL 16 (Free-Plan safe), ElastiCache Valkey 8.2 (TLS), 4 KMS Secrets Manager secrets |
| [`step-06-addons-karpenter-and-jenkins/`](./step-06-addons-karpenter-and-jenkins/) | `addons-jenkins-helm.tf` | `01` → `04` | Karpenter `1.15.5` + `EC2NodeClass`/`NodePool`, AWS LBC, ESO + `ClusterSecretStore`/`ExternalSecret`, `gp3` SC, `rds-ca-bundle`, Jenkins (+ fixed RBAC Role) & optional toggles (KEDA, Argo Rollouts, ArgoCD, Kyverno, Prometheus/Grafana/Loki) |
| [`step-07-outputs-and-validate/`](./step-07-outputs-and-validate/) | `outputs.tf` + CLI check | `01` → `02` | Key cluster/DB/ECR/ALB outputs, `kubeconfig_cmd`, `terraform fmt -check`, `init`, and `validate` |
