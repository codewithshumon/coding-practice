# Step 6 — Mini-Step 6.2: Install AWS LBC, External Secrets & `rds-ca-bundle`

**Folder:** `instructions/step-06-addons-karpenter-and-jenkins/`  
**Target File:** `../../addons-jenkins-helm.tf`  
**Cost:** **`$0.00`** (ALB only created once an `Ingress` is applied)  
**Previous:** [`01-install-karpenter-and-nodepool.md`](./01-install-karpenter-and-nodepool.md)  
**Next:** [`03-install-gp3-sc-and-jenkins.md`](./03-install-gp3-sc-and-jenkins.md)

---

## 1. What You Need to Do

Add to `addons-jenkins-helm.tf`:
* `kubernetes_namespace.voiceseek_prod` (`voiceseek-prod`)
* `helm_release.aws_lbc` (`eks/aws-load-balancer-controller` in `kube-system`, passing `clusterName`, `region`, `vpcId`, `serviceAccount.name = "aws-load-balancer-controller"`, `replicaCount = 1`)
* `helm_release.external_secrets` (`external-secrets/external-secrets` in `external-secrets`, `installCRDs = true`)
* `kubernetes_manifest.cluster_secret_store` (`aws-secretsmanager`) + `kubernetes_manifest.external_secret` (`voiceseek-app-secrets` extracting all 4 Secrets Manager secrets → 11 keys!)
* `data.http.rds_ca_bundle` (`https://truststore.pki.rds.amazonaws.com/${var.aws_region}/${var.aws_region}-bundle.pem`) + **`kubernetes_config_map.rds_ca_bundle`** in `voiceseek-prod`!

---

## 2. Why We Are Doing It

* **Fixes the Phase 1 RDS TLS error permanently:** Fetching AWS's official CA bundle straight into `ConfigMap/rds-ca-bundle` means `backend` and `prisma db push` connect to RDS over **full strict TLS** on the very first run!

---

## 3. What Will Happen After Doing It

* `IngressClass/alb` is ready, `voiceseek-app-secrets` has all 11 keys synced, and `rds-ca-bundle` is mounted and ready for VoiceSeek deployments.
