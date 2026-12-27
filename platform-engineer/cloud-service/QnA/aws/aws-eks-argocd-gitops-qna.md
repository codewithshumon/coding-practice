# Amazon EKS ArgoCD GitOps (Step 09.4) Q&A

**Services:** Amazon EKS (`v1.37`), ArgoCD (`argo/argo-cd`), GitHub, Jenkins, Terraform (`enable_argocd`)  
**Topic:** Push-Based CI/CD (`Jenkins kubectl apply`) vs. Pull-Based GitOps (`ArgoCD`), How Jenkins + ArgoCD Work Together in Production, Drift Detection & Self-Healing, and Accessing ArgoCD Safely

---

## Q1: Why use ArgoCD (`enable_argocd = true`) if Jenkins already runs `kubectl apply`?

### Short Summary

Right now, Jenkins uses **push-based CD** (it logs into the cluster with `jenkins-voiceseek-deployer` RBAC and runs `kubectl apply`). **ArgoCD** switches you to **pull-based GitOps**: Git is the **single source of truth**, ArgoCD continuously compares live EKS state against Git, visualizes every Pod/Service/Ingress in a clean UI, **auto-detects manual `kubectl` drift**, and **auto-heals** the cluster back to what's in Git!

---

### Detailed Explanation

#### 1. Push CI/CD vs. Pull GitOps

| Feature | Push (`Jenkins kubectl apply`) | Pull GitOps (`Jenkins CI` + `ArgoCD CD`) |
|---|---|---|
| **Who holds cluster deploy RBAC?** | External CI tool (Jenkins agent) | **ArgoCD *inside* the cluster only!** |
| **Detects manual `kubectl edit` drift?** | **No** (cluster silently drifts from Git!) | **Yes** (shows **`OutOfSync`** immediately!) |
| **Self-healing?** | No | **Yes** (`selfHeal: true` reverts manual changes automatically!) |
| **Instant Git rollback?** | Re-run old Jenkins pipeline | `git revert` → ArgoCD rolls back automatically in seconds! |
| **Audit trail?** | Jenkins console logs | **100% Git commits** (who changed what, when, and PR approval!) |

#### 2. Real-World Enterprise Pattern: Jenkins (CI) + ArgoCD (CD)

```text
Developer git push
   └──► Jenkins (CI): Rootless BuildKit → Push ECR (:aa2b9c6) → Trivy Scan
           └──► Updates image tag in GitOps repo (deploy/eks/01-workloads.yaml)
                   └──► ArgoCD (CD): Detects new Git commit → Syncs EKS automatically!
```

* **Jenkins** handles **CI** (building, scanning, pushing immutable images).
* **ArgoCD** handles **CD** (deploying, syncing, drift detection, rollback).

### Common Gotchas & Interview Takeaways

* **Watch out for infinite CI loops:** If Jenkins commits the new image tag back to the *same* `main` branch watched by a GitHub webhook, add `[skip ci]` to the commit message (or use a **separate** `voiceseek-gitops` config repo — the gold-standard production layout!).
* **`selfHeal: true` surprises during debugging:** If you run `kubectl patch` manually while `selfHeal: true` is ON, ArgoCD reverts your patch back within seconds! Always make fixes in Git (or pause auto-sync temporarily during emergencies).
* **Keep ArgoCD private in labs:** Access it cleanly with `kubectl port-forward svc/argocd-server -n argocd 8443:443` — zero extra public attack surface!
* **ArgoCD initial admin password:** Stored in Kubernetes secret `argocd-initial-admin-secret` (`kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d; echo`).

---

## Q2: What does every single line of the `enable_argocd` Terraform command do?

### Short Summary

It enables `enable_argocd = true` in `terraform.tfvars`, installs **only** `helm_release.argocd[0]` sequentially (`-parallelism=1`) using your auto-refreshing `voiceseek-tf` profile, and lists all ArgoCD Pods so you confirm every controller, repo-server, and UI server Pod is `Running`.

---

### Detailed Explanation

```bash
cd /mnt/D/acoscale-company/voiceseek/eks-infra
sed -i 's/enable_argocd        = false/enable_argocd        = true/' terraform.tfvars
grep enable_argocd terraform.tfvars
export AWS_PROFILE=voiceseek-tf
terraform apply -parallelism=1 -target='helm_release.argocd[0]'
kubectl get pods -n argocd
```

| Line / Flag | Exact Meaning | Why It Matters |
|---|---|---|
| **`sed -i 's/enable_argocd        = false/...true/' terraform.tfvars`** | Flips the ArgoCD feature flag in place (keeping alignment spacing). | Activates `count = var.enable_argocd ? 1 : 0` on `helm_release.argocd`. |
| **`grep enable_argocd terraform.tfvars`** | Confirms the line actually changed to `true`. | Catches spacing mismatches before running `apply`. |
| **`export AWS_PROFILE=voiceseek-tf`** | Uses your `credential_process` profile in `~/.aws/config`. | Pulls fresh STS tokens automatically without `eval`. |
| **`terraform apply -parallelism=1 -target='helm_release.argocd[0]'`** | Installs **only** ArgoCD sequentially (creating namespace `argocd` automatically). | Prevents OpenAPI download timeouts on slower Wi-Fi and skips unrelated `data.http` refreshes. |
| **`kubectl get pods -n argocd`** | Shows ArgoCD's Pods (`argocd-server`, `argocd-repo-server`, `argocd-application-controller`, `argocd-redis`, `argocd-dex-server`, etc.). | Confirms the entire GitOps control plane is healthy (`Running`). |

### Accessing ArgoCD UI Privately (Zero Extra ALB Cost!)

```bash
# 1. Print initial admin password (never paste in chat!)
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d; echo

# 2. Port-forward & open https://localhost:8443 (accept self-signed cert)
kubectl port-forward svc/argocd-server -n argocd 8443:443
```

---

## Q3: Why did `helm upgrade` say `another operation (install/upgrade/rollback) is in progress` — and how did deleting `sh.helm.release.v1.argocd.v1` + `terraform import` fix it?

### Short Summary

When a network drop (`connection reset by peer`) kills Terraform/Helm halfway through an install, Helm leaves a lock Secret (`sh.helm.release.v1.<release>.v1`) marked `pending-install` inside the namespace. Deleting that stuck Secret unlocks Helm so `helm upgrade --install` completes cleanly in seconds — and **`terraform import`** registers that release right back into Terraform state!

---

### Detailed Explanation

```bash
kubectl delete secret -n argocd -l owner=helm,name=argocd
helm upgrade --install argocd argo/argo-cd -n argocd --create-namespace --disable-openapi-validation --timeout 10m --wait
terraform import 'helm_release.argocd[0]' argocd/argocd
```

| Command | Exact Meaning | Why It Matters |
|---|---|---|
| **`kubectl delete secret -n argocd -l owner=helm,name=argocd`** | Deletes only Helm's release-history lock secret for `argocd` (label selector `-l`). | Clears the stuck `pending-install` lock so Helm allows a fresh install. |
| **`--disable-openapi-validation`** | Skips downloading the huge Kubernetes OpenAPI schema from the EKS API server. | Prevents home Wi-Fi timeouts/resets — installs ArgoCD in **~29 seconds** instead of timing out at 8 minutes! |
| **`terraform import 'helm_release.argocd[0]' argocd/argocd`** | Records the live `<namespace>/<release>` inside Terraform's state file without recreating it. | Keeps `terraform.tfstate` 100% synced so `terraform destroy` later removes ArgoCD cleanly too! |


