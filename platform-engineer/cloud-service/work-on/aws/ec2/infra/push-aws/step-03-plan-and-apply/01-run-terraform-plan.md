# Step 3 — Mini-Step 3.1: Run `terraform fmt -check`, `validate` & `terraform plan`

**Folder:** `push-aws/step-03-plan-and-apply/`  
**Cost:** `$0.00` (read-only dry run, zero AWS resources created)  
**Previous:** [`../step-02-configure-tfvars/02-export-db-password-env-var.md`](../step-02-configure-tfvars/02-export-db-password-env-var.md)  
**Next:** [`02-run-terraform-apply.md`](./02-run-terraform-apply.md)

---

## 1. What You Need to Do

Run these commands from inside `/mnt/D/acoscale-company/voiceseek/infra`:

```bash
cd /mnt/D/acoscale-company/voiceseek/infra
terraform fmt -check
terraform init
terraform validate
terraform plan -out=tfplan
```

---

## 2. Why We Are Doing It

* `terraform fmt -check` and `terraform validate` verify syntax and references offline.
* `terraform plan -out=tfplan` connects read-only to AWS (`us-east-2`), inspects `data.aws_caller_identity` and `data.aws_availability_zones`, compares your `.tf` files against `terraform.tfstate`, and saves an exact binary execution plan (`tfplan`).
* Saving `-out=tfplan` guarantees `terraform apply tfplan` creates **strictly** what you just reviewed — nothing surprises you!

---

## 3. What Will Happen After Doing It

* Terraform prints every resource it intends to create (`+ create`) ending with a summary line like `Plan: ~80 to add, 0 to change, 0 to destroy.`
* A local file `tfplan` is created (make sure NOT to commit `tfplan` to Git; delete it after applying or destroying).
* **AWS changes made:** **Zero (`$0.00`)** — nothing has been provisioned in AWS yet!
