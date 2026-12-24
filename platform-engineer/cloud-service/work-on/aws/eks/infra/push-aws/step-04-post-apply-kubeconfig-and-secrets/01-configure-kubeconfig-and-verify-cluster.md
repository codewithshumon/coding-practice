# Step 4 — Mini-Step 4.1: Configure `kubeconfig` & Verify Core Cluster Health

**Folder:** `push-aws/step-04-post-apply-kubeconfig-and-secrets/`  
**Previous:** [`../step-03-plan-and-apply/03-inspect-terraform-outputs.md`](../step-03-plan-and-apply/03-inspect-terraform-outputs.md)  
**Next:** [`02-verify-eso-secrets-and-optional-telephony.md`](./02-verify-eso-secrets-and-optional-telephony.md)

---

## 1. What You Need to Do

```bash
eval "$(terraform -chdir=/mnt/D/acoscale-company/voiceseek/eks-infra output -raw kubeconfig_cmd)"
kubectl get nodes
kubectl get ec2nodeclass,nodepool
kubectl get pods -A
kubectl get configmap rds-ca-bundle -n voiceseek-prod
```

---

## 2. Why We Are Doing It

* Verifies all 2 `c7i-flex.large` nodes, Karpenter (`READY=True`), LBC, ESO, `ebs-csi-controller` (`6/6`), `jenkins-0` (`2/2`, PVC `Bound`), and `rds-ca-bundle` are healthy *before* deploying VoiceSeek.

---

## 3. What Will Happen After Doing It

* You see 100% green core infrastructure — zero Phase 1 manual fixes required!
