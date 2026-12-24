# Step 7 — Mini-Step 7.2: Run `terraform fmt -check`, `init -backend=false` & `validate`

**Folder:** `instructions/step-07-outputs-and-validate/`  
**Cost:** **`$0.00`** (offline check — creates zero AWS resources!)  
**Previous:** [`01-define-outputs.md`](./01-define-outputs.md)  
**Next:** [`../../push-aws/README.md`](../../push-aws/README.md)

---

## 1. What You Need to Do

Once all `.tf` files (`T1`–`T7`) are written inside `/mnt/D/acoscale-company/voiceseek/eks-infra`:

```bash
cd /mnt/D/acoscale-company/voiceseek/eks-infra
terraform fmt -check -recursive
terraform init -backend=false
terraform validate
```

---

## 2. Why We Are Doing It

* Catches formatting drift, typos, broken resource references, missing variables, and provider version conflicts **for `$0.00`** before you ever run `terraform plan` or `apply` against AWS.

---

## 3. What Will Happen After Doing It

* You get **`Success! The configuration is valid.`** — confirming your entire EKS Terraform stack is ready for [`push-aws/`](../../push-aws/README.md)!
