# Step 2 — Mini-Step 2.2: Export `TF_VAR_db_password` in RAM

**Folder:** `push-aws/step-02-configure-tfvars/`  
**Cost:** `$0.00`  
**Previous:** [`01-create-terraform-tfvars.md`](./01-create-terraform-tfvars.md)  
**Next:** [`../step-03-plan-and-apply/01-run-terraform-plan.md`](../step-03-plan-and-apply/01-run-terraform-plan.md)

---

## 1. What You Need to Do

In the **same terminal session** where you will run `terraform plan` and `terraform apply`, export your RDS PostgreSQL master password (8+ chars, avoid `/`, `@`, `"`, `'`, space):

```bash
export TF_VAR_db_password="VoiceSeekProdDb2026!"
```

*(Replace with your own strong password. If you close the terminal window later, you must export it again in the new window.)*

---

## 2. Why We Are Doing It

* `TF_VAR_<variable_name>` is Terraform's built-in environment variable convention: `TF_VAR_db_password` feeds `variable "db_password"` (which has `sensitive = true` in [`../variables.tf`](../variables.tf)).
* Passing DB passwords in shell RAM instead of writing them inside `terraform.tfvars` prevents secrets from ever sitting in plain text in `.tfvars` files on disk.

---

## 3. What Will Happen After Doing It

* Terraform reads `var.db_password` silently without prompting interactively and masks it as `(sensitive value)` in `terraform plan` / `apply` terminal logs.
* Next, we run `terraform plan` (**Step 3**) to preview everything before creating anything in AWS!
