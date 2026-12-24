# Step 2 — Mini-Step 2.2: Choose Feature Toggles & DB Password Strategy

**Folder:** `push-aws/step-02-configure-tfvars/`  
**Cost:** `$0.00`  
**Previous:** [`01-create-terraform-tfvars.md`](./01-create-terraform-tfvars.md)  
**Next:** [`../step-03-plan-and-apply/01-run-terraform-plan.md`](../step-03-plan-and-apply/01-run-terraform-plan.md)

---

## 1. What You Need to Do

In `terraform.tfvars`:
1. **Recommended first apply:** Keep all optional stacks `false` (`enable_keda`, `enable_argo_rollouts`, `enable_argocd`, `enable_kyverno`, `enable_observability`, `enable_jenkins_ingress`). Flip them `true` one at a time *after* the core stack is healthy!
2. **DB Password:** Leave `db_password = ""` so Terraform auto-generates a strong URL-safe password (`random_password.db`) and injects it straight into `voiceseek/eks/db` — OR pass it in RAM only:
   ```bash
   read -s -p "DB password: " TF_VAR_db_password && echo && export TF_VAR_db_password
   ```

---

## 2. Why We Are Doing It

* Starting with core toggles only keeps your first `terraform apply` fast (~15–18 min) and safely fits on `2 × c7i-flex.large`.
* Auto-generating `db_password` eliminates manual password handling and special-character URI bugs.

---

## 3. What Will Happen After Doing It

* `terraform.tfvars` is fully configured and ready for `terraform plan`.
