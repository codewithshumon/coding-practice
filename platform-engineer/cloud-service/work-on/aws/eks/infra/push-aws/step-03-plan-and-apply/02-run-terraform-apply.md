# Step 3 — Mini-Step 3.2: Run `terraform apply tfplan`

**Folder:** `push-aws/step-03-plan-and-apply/`  
**Cost:** **Hourly AWS charges start here** (stop anytime with `push-aws/step-07`!)  
**Previous:** [`01-run-terraform-plan.md`](./01-run-terraform-plan.md)  
**Next:** [`03-inspect-terraform-outputs.md`](./03-inspect-terraform-outputs.md)

---

## 1. What You Need to Do

```bash
cd /mnt/D/acoscale-company/voiceseek/eks-infra
terraform apply tfplan
rm -f tfplan
```

*(Expect ~15–20 minutes total: EKS control plane ~10m, node group ~3m, RDS/Valkey ~5–8m, Helm add-ons ~3–5m.)*

---

## 2. Why We Are Doing It

* Provisions the entire VPC, KMS, IAM, Pod Identity, ECR, EKS `1.37`, `system-ng-x86`, RDS, Valkey, S3, Secrets, Karpenter, LBC, ESO, `rds-ca-bundle`, `gp3` SC, and Jenkins in one repeatable command.
* Deleting `tfplan` removes the local binary plan file containing sensitive attributes.

---

## 3. What Will Happen After Doing It

* Terraform prints **`Apply complete!`** followed by all clean `outputs.tf` values.
