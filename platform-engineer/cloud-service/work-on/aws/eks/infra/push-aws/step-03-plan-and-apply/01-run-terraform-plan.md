# Step 3 — Mini-Step 3.1: Run `terraform fmt -check`, `init`, `validate` & `plan`

**Folder:** `push-aws/step-03-plan-and-apply/`  
**Cost:** **`$0.00`** (read-only dry run — zero AWS resources created!)  
**Previous:** [`../step-02-configure-tfvars/02-choose-feature-toggles-and-db-password.md`](../step-02-configure-tfvars/02-choose-feature-toggles-and-db-password.md)  
**Next:** [`02-run-terraform-apply.md`](./02-run-terraform-apply.md)

---

## 1. What You Need to Do

```bash
cd /mnt/D/acoscale-company/voiceseek/eks-infra
terraform fmt -check -recursive
terraform init
terraform validate
terraform plan -out=tfplan
```

---

## 2. Why We Are Doing It

* Reviews every single AWS, Kubernetes, and Helm resource (`+ create`) **before** spending a single penny.
* Saving `-out=tfplan` guarantees `terraform apply tfplan` creates *strictly* what you reviewed.

---

## 3. What Will Happen After Doing It

* Terraform outputs a summary like `Plan: ~90 to add, 0 to change, 0 to destroy.` and saves `tfplan` locally (gitignored).
