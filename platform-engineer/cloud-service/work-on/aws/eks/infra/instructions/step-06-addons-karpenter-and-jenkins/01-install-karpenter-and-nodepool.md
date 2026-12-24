# Step 6 — Mini-Step 6.1: Install Karpenter `1.15.5`, `EC2NodeClass` & `NodePool`

**Folder:** `instructions/step-06-addons-karpenter-and-jenkins/`  
**Target File:** `../../addons-jenkins-helm.tf`  
**Cost:** **`$0.00`** controller (only pays for extra EC2 nodes when workloads need them!)  
**Previous:** [`../step-05-storage-and-managed-data/03-create-four-kms-secrets.md`](../step-05-storage-and-managed-data/03-create-four-kms-secrets.md)  
**Next:** [`02-install-lbc-eso-and-rds-ca.md`](./02-install-lbc-eso-and-rds-ca.md)

---

## 1. What You Need to Do

Add to `addons-jenkins-helm.tf`:
* `helm_release.karpenter` from OCI registry `oci://public.ecr.aws/karpenter/karpenter` (`version = var.karpenter_version`, namespace `karpenter`, `serviceAccount.name = "karpenter"`, `settings.clusterName`, `settings.clusterEndpoint`)
* `kubernetes_manifest.ec2_node_class` (`voiceseek-default` selecting `karpenter.sh/discovery = var.cluster_name` subnets & cluster SG, role `KarpenterNodeRole-${var.cluster_name}`, AL2023 AMI family)
* `kubernetes_manifest.node_pool` (`voiceseek-apps`: pinned to `amd64`, `on-demand`, `var.karpenter_instance_types`, `WhenEmptyOrUnderutilized`, `consolidateAfter: 30s`, `limits: cpu=8, memory=16Gi`)

---

## 2. Why We Are Doing It

* **True elastic scaling in ~30 seconds:** When you enable optional Phase 3 stacks (Prometheus/Grafana/Loki, ArgoCD, Kyverno), Karpenter launches a `c7i-flex.large` or `m7i-flex.large` node automatically — and deletes it 30s after the pods are removed!

---

## 3. What Will Happen After Doing It

* Both `EC2NodeClass/voiceseek-default` and `NodePool/voiceseek-apps` come up `READY = True` automatically on `terraform apply`.
