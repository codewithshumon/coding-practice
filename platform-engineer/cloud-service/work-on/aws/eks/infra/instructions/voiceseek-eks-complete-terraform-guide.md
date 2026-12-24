# VoiceSeek Amazon EKS — Complete Terraform Guide (`T1`–`T7`)

Combined master blueprint for building the full **VoiceSeek (`acoscale/voiceseek`)** Amazon EKS stack with Terraform (`eks-infra/`), incorporating every **Phase 1 production & Free-Plan lesson learned**.

* **Mini-Step Instructions:** [`./README.md`](./README.md)
* **Live AWS Deploy Guide:** [`../push-aws/README.md`](../push-aws/README.md)

---

## Architecture Summary

```text
Internet → Namecheap CNAME (voiceseek.shumon.site)
   └──► Shared HTTPS ALB (ACM *.shumon.site, group.name: voiceseek-shared)
           ├── /api/v1, /health, /socket.io → backend:4000 (Pod Identity + rds-ca-bundle TLS)
           └── /                            → frontend:3000 (zero AWS IAM!)
                  └── internal only         → dialer:8080 (Pod Identity, NO s3:DeleteObject)

EKS 1.37 (3 Private App /19 Subnets, Standard Support, KMS etcd)
   ├── Managed Node Group: system-ng-x86 (2 × c7i-flex.large, AL2023 x86_64)
   ├── Karpenter 1.15.5 (on-demand c7i-flex.large / m7i-flex.large, auto-consolidate 30s)
   ├── 6 Managed Add-ons + 7 EKS Pod Identity Bindings (zero static AWS keys)
   ├── External Secrets Operator → 4 KMS Secrets Manager secrets (11 keys)
   ├── Jenkins Controller (10 GiB KMS gp3 PVC) → Rootless BuildKit + Trivy + ECR + Deploy
   └── Feature-Toggled Stacks: KEDA, Argo Rollouts, ArgoCD, Kyverno, Prometheus/Grafana/Loki

Isolated Data Subnets (local route only — zero internet route!)
   ├── RDS PostgreSQL 16.16 (db.t4g.micro, KMS, strict TLS via us-east-2-bundle.pem)
   └── ElastiCache Valkey 8.2 (cache.t4g.micro, Cluster Mode Disabled, TLS required)
```

---

## Phase 1 Fixes Baked Directly Into Terraform (Day 1)

| Phase 1 Issue Hit Live | Exact Terraform Fix |
|---|---|
| `t4g.medium` blocked on AWS Free Plan | Default `system_node_instance_types = ["c7i-flex.large"]`, `AL2023_x86_64_STANDARD` |
| RDS `backup_retention_period > 0` blocked on Free Plan | Default `rds_backup_retention_period = 0`, Performance Insights `false` |
| `pvc/jenkins` stuck `InvalidVolume.NotFound` (KMS grant) | Inline `VoiceSeekEBSCsiKMSPolicy` on `voiceseek-ebs-csi-pod-role` |
| `ebs-csi-controller` `CrashLoopBackOff` on first boot | `aws_eks_pod_identity_association` wired inside `eks-cluster.tf` |
| Jenkins `Deploy to EKS` failed in `1s` (`Forbidden` on SA) | `serviceaccounts` included in `jenkins-voiceseek-deployer` `Role` |
| Backend `TlsConnectionError` (self-signed RDS CA in Alpine) | `data.http.rds_ca_bundle` → `ConfigMap/rds-ca-bundle` + `NODE_EXTRA_CA_CERTS` |
| Short-lived `aws_eks_cluster_auth` 15m token expiry | `kubernetes`/`helm` providers use `aws eks get-token` `exec` plugin |
| Kaniko archived (June 2025) | Jenkins uses **Rootless BuildKit (`moby/buildkit:rootless`)** |

---

## Build Sequence (`T1`–`T7`)

1. **Step 01 (`T1`)** — `.gitignore`, `versions.tf`, `providers.tf`, `variables.tf`, `terraform.tfvars.example`
2. **Step 02 (`T2`)** — `vpc.tf` (`10.10.0.0/16`, 9 subnets, tags, IGW, NAT GW, S3 Gateway Endpoint, optional Flow Logs)
3. **Step 03 (`T3`)** — `iam-kms-ecr.tf` (KMS CMK, Cluster/Node roles, 7 Pod Identity roles, 3 immutable ECR repos)
4. **Step 04 (`T4`)** — `eks-cluster.tf` (EKS `1.37`, Access Entries, 6 add-ons, 7 Pod Identity bindings, `system-ng-x86`)
5. **Step 05 (`T5`)** — `storage-data.tf` (S3 media, Data SG, RDS PG 16, Valkey 8.2, 4 KMS secrets)
6. **Step 06 (`T6`)** — `addons-jenkins-helm.tf` (Karpenter, LBC, ESO, `rds-ca-bundle`, `gp3` SC, Jenkins + optional toggles)
7. **Step 07 (`T7`)** — `outputs.tf` + `terraform fmt -check && terraform init -backend=false && terraform validate`
