# EKS Step 11 — Mini-Step 11.1: Upgrades, Velero DR, Terraform Layout & FinOps

**Folder:** `eks/step-11-upgrades-dr-terraform-and-teardown/`  
**Cost:** **`$0.00`** local planning/code  
**Previous:** [`../step-10-policy-security-and-observability/02-prometheus-grafana-loki-and-alarms.md`](../step-10-policy-security-and-observability/02-prometheus-grafana-loki-and-alarms.md)  
**Next:** [`02-complete-eks-teardown-cost-control.md`](./02-complete-eks-teardown-cost-control.md)

---

## 1. Zero-Downtime Upgrade Checklist
1. Scan manifests with **`pluto`** / **`kubent`** for deprecated Kubernetes APIs.
2. Upgrade **1 minor version at a time** (always stay on **Standard Support**, `$0.10/hr` vs `$0.60/hr` Extended Support!).
3. Order: Control Plane → Managed Add-ons → System Node Group → Karpenter Drift (respecting every `PDB`).

## 2. Production Terraform Layout (`eks-infra/`)
```text
eks-infra/
├── 01-network/          # terraform-aws-modules/vpc/aws (3 AZs, /19 private, tags, S3 GW endpoint)
├── 02-data/             # RDS, ElastiCache, S3, KMS, Secrets Manager, ECR
├── 03-eks-cluster/      # terraform-aws-modules/eks/aws (Access Entries, System NG, Add-ons)
├── 04-eks-addons/       # Karpenter, AWS LBC, ESO, Jenkins, ArgoCD, Prometheus (Helm provider)
└── 05-gitops-bootstrap/ # Root ArgoCD App-of-Apps
```

## 3. Top EKS Cost Levers (FinOps)
* Karpenter **Spot + Graviton (`arm64`) + Consolidation** (`45–65%` compute savings).
* Single shared ALB (`group.name: voiceseek-shared`).
* **S3 Gateway Endpoint (`$0.00`)** so ECR image layer pulls bypass NAT Gateway GB charges!
* **OpenCost / Kubecost** for per-namespace cost visibility.

---

## 4. Next Step
When finished testing, tear everything down cleanly in **[`02-complete-eks-teardown-cost-control.md`](./02-complete-eks-teardown-cost-control.md)**.
