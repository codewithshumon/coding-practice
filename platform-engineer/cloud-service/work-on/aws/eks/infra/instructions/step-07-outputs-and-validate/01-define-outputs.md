# Step 7 — Mini-Step 7.1: Define `outputs.tf`

**Folder:** `instructions/step-07-outputs-and-validate/`  
**Target File:** `../../outputs.tf`  
**Cost:** `$0.00`  
**Previous:** [`../step-06-addons-karpenter-and-jenkins/04-optional-keda-argocd-kyverno-observability.md`](../step-06-addons-karpenter-and-jenkins/04-optional-keda-argocd-kyverno-observability.md)  
**Next:** [`02-run-fmt-init-and-validate.md`](./02-run-fmt-init-and-validate.md)

---

## 1. What You Need to Do

Expose the key operational values in `outputs.tf`:
* `cluster_name`, `cluster_endpoint`, `kubeconfig_cmd` (`aws eks update-kubeconfig --region ... --name ...`)
* `vpc_id`, `public_subnet_ids`, `private_app_subnet_ids`, `data_subnet_ids`
* `kms_key_arn`, `media_bucket_name`, `ecr_repository_urls`
* `rds_endpoint`, `valkey_primary_endpoint`
* `jenkins_port_forward_cmd` (`kubectl -n jenkins port-forward svc/jenkins 8080:8080`)
* `jenkins_admin_password_cmd` (helper command to read the secret directly from the pod — never outputs the raw password!)

---

## 2. Why We Are Doing It

* **Zero console hunting:** Everything needed for `kubectl`, Jenkins, ECR, RDS, and Namecheap DNS prints neatly at the end of `terraform apply` (or anytime via `terraform output`).

---

## 3. What Will Happen After Doing It

* One command (`terraform output`) gives you every connection endpoint and helper command without exposing secrets.
