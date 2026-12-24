# Step 6 — Mini-Step 6.3: Create KMS `gp3` StorageClass, Jenkins & Fixed RBAC Role

**Folder:** `instructions/step-06-addons-karpenter-and-jenkins/`  
**Target File:** `../../addons-jenkins-helm.tf`  
**Cost:** `10 GiB gp3` EBS (`~$0.80/mo` prorated)  
**Previous:** [`02-install-lbc-eso-and-rds-ca.md`](./02-install-lbc-eso-and-rds-ca.md)  
**Next:** [`04-optional-keda-argocd-kyverno-observability.md`](./04-optional-keda-argocd-kyverno-observability.md)

---

## 1. What You Need to Do

Add to `addons-jenkins-helm.tf`:
* `kubernetes_storage_class_v1.gp3` (default `true`, `ebs.csi.aws.com`, `WaitForFirstConsumer`, `allow_volume_expansion = true`, `encrypted = "true"`, `kmsKeyId = aws_kms_key.eks.arn`)
* `helm_release.jenkins` (gated by `count = var.enable_jenkins ? 1 : 0`, `10Gi gp3`, `ClusterIP`, pre-installed plugins: `kubernetes`, `workflow-aggregator`, `git`, `github`, `pipeline-stage-view`)
* `kubernetes_service_account_v1.jenkins_agent` (`jenkins-agent-sa` in `jenkins`)
* `kubernetes_role_v1.jenkins_deployer` + `RoleBinding` in `voiceseek-prod` — **including `serviceaccounts` from Day 1!**
* Optional `kubernetes_ingress_v1.jenkins` (gated by `var.enable_jenkins_ingress`, sharing `group.name: voiceseek-shared` at `https://jenkins.shumon.site` for instant GitHub webhooks — **`$0.00` extra ALB cost**!)

---

## 2. Why We Are Doing It

* **Fixes the Phase 1 1-second `Deploy to EKS` failure permanently:** Adding `serviceaccounts` to `jenkins-voiceseek-deployer` means Build `#1` creates `backend-sa`, `dialer-sa`, and `frontend-sa` cleanly without RBAC errors!

---

## 3. What Will Happen After Doing It

* Jenkins boots `2/2 Running` with a KMS-encrypted `10 GiB gp3` PVC `Bound` immediately on the first apply.
