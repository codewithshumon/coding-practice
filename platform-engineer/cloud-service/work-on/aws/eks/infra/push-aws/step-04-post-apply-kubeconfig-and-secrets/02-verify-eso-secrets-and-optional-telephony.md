# Step 4 — Mini-Step 4.2: Verify ESO Synced All 11 Keys (+ Optional Real API Keys)

**Folder:** `push-aws/step-04-post-apply-kubeconfig-and-secrets/`  
**Previous:** [`01-configure-kubeconfig-and-verify-cluster.md`](./01-configure-kubeconfig-and-verify-cluster.md)  
**Next:** [`../step-05-jenkins-setup-build-and-init-db/01-login-jenkins-and-add-github-cred.md`](../step-05-jenkins-setup-build-and-init-db/01-login-jenkins-and-add-github-cred.md)

---

## 1. What You Need to Do

```bash
kubectl get clustersecretstore,externalsecret -n voiceseek-prod
kubectl get secret voiceseek-app-secrets -n voiceseek-prod -o jsonpath='{.data}' | jq -r 'keys[]'
```

*(Optional: update `voiceseek/eks/telephony` in AWS Secrets Manager with real Twilio/OpenAI/Stripe keys — `ignore_changes = [secret_string]` keeps Terraform from overwriting them!)*

---

## 2. Why We Are Doing It

* Confirms External Secrets Operator pulled all 4 KMS Secrets Manager secrets (`DATABASE_URL`, `REDIS_URL`, `JWT_*`, `TELEPHONY_*` — 11 keys total) into Kubernetes automatically.

---

## 3. What Will Happen After Doing It

* `ClusterSecretStore` = `Valid` (`True`), `ExternalSecret` = `SecretSynced` (`True`), and all 11 keys are listed.
