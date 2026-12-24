# Step 1 — Mini-Step 1.4: Define Typed Variables & `terraform.tfvars.example`

**Folder:** `instructions/step-01-scaffold-providers-and-variables/`  
**Target Files:** [`../../variables.tf`](../../variables.tf), [`../../terraform.tfvars.example`](../../terraform.tfvars.example)  
**Cost:** `$0.00`  
**Previous:** [`03-configure-aws-and-k8s-providers.md`](./03-configure-aws-and-k8s-providers.md)  
**Next:** [`../step-02-vpc-and-subnets/01-define-vpc-and-nine-subnets.md`](../step-02-vpc-and-subnets/01-define-vpc-and-nine-subnets.md)

---

## 1. What You Need to Do

Define strongly typed variables with **Free-Plan safe defaults learned in Phase 1**:
* Core naming & cluster: `aws_region = "us-east-2"`, `cluster_name = "voiceseek-eks-prod"`, `kubernetes_version = "1.37"`
* Reusable `$0.00` assets: `domain_name = "voiceseek.shumon.site"`, `acm_certificate_arn`
* Compute: `system_node_instance_types = ["c7i-flex.large"]`, `karpenter_version = "1.15.5"`, `karpenter_instance_types = ["c7i-flex.large", "m7i-flex.large"]`
* Data tier: `rds_engine_version = "16.16"`, `rds_backup_retention_period = 0`, `valkey_engine_version = "8.2"`, `db_password` (`sensitive = true`)
* **Feature toggles** for optional Phase 3 stacks: `enable_jenkins`, `enable_jenkins_ingress`, `enable_keda`, `enable_argo_rollouts`, `enable_argocd`, `enable_kyverno`, `enable_observability`

---

## 2. Why We Are Doing It

* **Prevents Phase 1 Free-Plan errors on Day 1:** Defaults already avoid `t4g.medium` (blocked on Free Plan) and RDS `backup_retention_period > 0` errors.
* **FinOps feature toggles:** Running KEDA + Argo Rollouts + ArgoCD + Kyverno + Prometheus/Grafana/Loki simultaneously exceeds `2 × 4 GiB` RAM. Feature flags let you enable one stack at a time (`terraform apply`) — Karpenter launches extra capacity only when needed!

---

## 3. What Will Happen After Doing It

* Every resource across `T2`–`T7` stays reusable and DRY — switching regions, node sizes, or optional stacks requires editing only `terraform.tfvars`.
