# EKS Step 9 — Mini-Step 9.4: Wire GitHub Webhook & Optional ArgoCD GitOps Sync

**Phase:** 1 (AWS Console + CLI) | **Folder:** `eks/step-09-jenkins-cicd-and-gitops/`  
**Cost:** **`$0.00`** extra software  
**Previous:** [`03-create-declarative-jenkinsfile-and-ecr-push.md`](./03-create-declarative-jenkinsfile-and-ecr-push.md)  
**Next:** [`../step-10-policy-security-and-observability/01-kyverno-policies-and-networkpolicy.md`](../step-10-policy-security-and-observability/01-kyverno-policies-and-networkpolicy.md)

---

## 1. Automatic `git push origin main` Trigger (GitHub Webhook)
1. In Jenkins → **New Item → Multibranch Pipeline** (`voiceseek`) → Branch Source: `GitHub` (`acoscale/voiceseek`, credential `github-voiceseek-token`).
2. In GitHub repo **`Settings → Webhooks → Add webhook`**:
   * **Payload URL:** `https://jenkins.shumon.site/github-webhook/` *(requires Ingress/Cloudflare Tunnel; protect with webhook secret & WAF rate-limit!)*
   * **Content type:** `application/json`
   * **Events:** `Just the push event` (+ `Pull requests` for CI checks!).

## 2. Optional Upgrade: Decouple CD with ArgoCD (Enterprise GitOps)
* Install ArgoCD in `argocd` namespace:
  ```bash
  kubectl create namespace argocd
  helm repo add argo https://argoproj.github.io/argo-helm
  helm upgrade --install argocd argo/argo-cd -n argocd --wait
  ```
* Instead of Jenkins running `helm upgrade` directly against production EKS, **Jenkins only pushes the new image tag (`${SHORT_SHA}`) to Git**, and **ArgoCD pulls & reconciles** `voiceseek-prod` automatically (self-healing any manual `kubectl edit` drift within 3 minutes!).

---

## 3. Next Step
Proceed to **[`../step-10-policy-security-and-observability/01-kyverno-policies-and-networkpolicy.md`](../step-10-policy-security-and-observability/01-kyverno-policies-and-observability.md)**.
