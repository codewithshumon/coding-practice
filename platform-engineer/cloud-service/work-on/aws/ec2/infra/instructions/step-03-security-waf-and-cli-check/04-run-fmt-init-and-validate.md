# Step 3 — Mini-Step 3.4: Run `terraform fmt -check`, `init` & `validate`

**Folder:** `instructions/step-03-security-waf-and-cli-check/`  
**Cost:** `$0.00` (local CLI check only)  
**Previous:** [`03-create-regional-waf-web-acl.md`](./03-create-regional-waf-web-acl.md)  
**Next:** [`../step-04-iam-kms-and-secrets/01-create-kms-cmk-and-asg-grant.md`](../step-04-iam-kms-and-secrets/01-create-kms-cmk-and-asg-grant.md)

---

## 1. What You Need to Do

Run these commands inside `infra/`:

```bash
cd /mnt/D/acoscale-company/voiceseek/infra
terraform fmt -check
terraform init
terraform validate
```

---

## 2. Why We Are Doing It

* `cd` moves into the folder holding `*.tf` files (Terraform ignores `instructions/` and `push-aws/`).
* `terraform fmt -check` checks HashiCorp HCL formatting (`0` = clean, `3` = fix with `terraform fmt`).
* `terraform init` downloads `hashicorp/aws ~> 5.80` into `.terraform/` (ignored by `.gitignore`) and locks exact SHA-256 checksums in `.terraform.lock.hcl`.
* `terraform validate` offline-checks HCL syntax, types, and cross-file links (`vpc.tf` → `aws_security_group.tiers["vpce"].id` in `security-waf.tf`).

---

## 3. What Will Happen After Doing It

* `.terraform/` and `.terraform.lock.hcl` appear on disk (`$0.00` AWS impact).
* `terraform validate` prints **`Success! The configuration is valid.`**
