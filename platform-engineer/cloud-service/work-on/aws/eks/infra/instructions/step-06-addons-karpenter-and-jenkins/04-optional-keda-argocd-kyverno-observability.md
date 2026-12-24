# Step 6 — Mini-Step 6.4: Feature-Toggled Optional Stacks (Steps 08.2, 09.4 & 10!)

**Folder:** `instructions/step-06-addons-karpenter-and-jenkins/`  
**Target File:** `../../addons-jenkins-helm.tf`  
**Cost:** **`$0.00`** while toggles are `false`; Karpenter scales nodes automatically when toggled `true`!  
**Previous:** [`03-install-gp3-sc-and-jenkins.md`](./03-install-gp3-sc-and-jenkins.md)  
**Next:** [`../step-07-outputs-and-validate/01-define-outputs.md`](../step-07-outputs-and-validate/01-define-outputs.md)

---

## 1. What You Need to Do

Add **5 optional `helm_release` blocks** controlled cleanly by `count = var.enable_* ? 1 : 0`:
1. **Step 08.2 — `enable_keda`:** `kedacore/keda` (`keda` ns) for queue/event-driven autoscaling
2. **Step 08.2 — `enable_argo_rollouts`:** `argo/argo-rollouts` (`argo-rollouts` ns) for canary & blue-green deployments
3. **Step 09.4 — `enable_argocd`:** `argo/argo-cd` (`argocd` ns) for GitOps continuous delivery
4. **Step 10.1 — `enable_kyverno`:** `kyverno/kyverno` (`kyverno` ns) for admission policy enforcement
5. **Step 10.2 — `enable_observability`:** `prometheus-community/kube-prometheus-stack` + `grafana/loki` (`monitoring` ns) for metrics, dashboards & logs

---

## 2. Why We Are Doing It

* **Learn every advanced platform tool without blowing your Free-Plan RAM:** Keep unused toggles `false` during core deploy (`2 × c7i-flex.large`), flip one toggle to `true` in `terraform.tfvars` → `terraform apply` → learn & test → flip back to `false` to reclaim resources cleanly!

---

## 3. What Will Happen After Doing It

* Every remaining optional item from Phase 1 (`Step 08.2`, `09.4`, `10.1`, `10.2`) lives cleanly as declarative, repeatable Terraform code.
