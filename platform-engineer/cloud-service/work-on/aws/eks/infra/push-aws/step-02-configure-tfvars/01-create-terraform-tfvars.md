# Step 2 — Mini-Step 2.1: Create `terraform.tfvars` from Template

**Folder:** `push-aws/step-02-configure-tfvars/`  
**Cost:** `$0.00`  
**Previous:** [`../step-01-prerequisites/03-prepare-github-pat-for-jenkins.md`](../step-01-prerequisites/03-prepare-github-pat-for-jenkins.md)  
**Next:** [`02-choose-feature-toggles-and-db-password.md`](./02-choose-feature-toggles-and-db-password.md)

---

## 1. What You Need to Do

Copy `terraform.tfvars.example` to your gitignored `terraform.tfvars`:

```bash
cd /mnt/D/acoscale-company/voiceseek/eks-infra
cp terraform.tfvars.example terraform.tfvars
```

Verify `acm_certificate_arn` matches your `ISSUED` `*.shumon.site` ARN.

---

## 2. Why We Are Doing It

* Separates your personal/account-specific settings (`terraform.tfvars`, gitignored) from reusable Terraform code committed to Git.

---

## 3. What Will Happen After Doing It

* `git status` confirms `terraform.tfvars` is ignored and safe.
