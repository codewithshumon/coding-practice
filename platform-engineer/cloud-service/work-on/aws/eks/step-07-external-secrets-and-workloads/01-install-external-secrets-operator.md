# EKS Step 7 — Mini-Step 7.1: Install External Secrets Operator (ESO)

**Folder:** `eks/step-07-external-secrets-and-workloads/`  
**Cost:** **`$0.00`** extra  
**Previous:** [`../step-06-ingress-alb-waf-and-dns/03-cutover-dns-and-verify-https.md`](../step-06-ingress-alb-waf-and-dns/03-cutover-dns-and-verify-https.md)  
**Next:** [`02-deploy-voiceseek-helm-workloads.md`](./02-deploy-voiceseek-helm-workloads.md)

---

## 1. Install ESO via Helm (Uses Pod Identity `voiceseek-eso-pod-role`)

```bash
helm repo add external-secrets https://charts.external-secrets.io
helm repo update
helm upgrade --install external-secrets external-secrets/external-secrets \
  -n external-secrets --create-namespace --wait
```

## 2. Create `ClusterSecretStore` + `ExternalSecret`
* Syncs `voiceseek/eks/db`, `redis`, `jwt`, and `telephony` directly from AWS Secrets Manager into KMS-encrypted Kubernetes `Secret` objects inside `voiceseek-prod` every `1h` (`refreshInterval: 1h`).
* **Zero plaintext secrets in Git or `values.yaml`!**

---

## 3. Verification & Next Step
```bash
kubectl get externalsecret,secret -n voiceseek-prod
```
Confirm `STATUS = SecretSynced`, then go to **[`02-deploy-voiceseek-helm-workloads.md`](./02-deploy-voiceseek-helm-workloads.md)**.
