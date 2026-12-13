# Step 3 — Mini-Step 3.1: Create 8 Chained Security Groups (`security-waf.tf`)

**Folder:** `instructions/step-03-security-waf-and-cli-check/`  
**Target File:** [`../../security-waf.tf`](../../security-waf.tf) (`L1-L137`)  
**Cost:** `$0.00`  
**Previous:** [`../step-02-vpc-and-endpoints/04-enable-parquet-vpc-flow-logs.md`](../step-02-vpc-and-endpoints/04-enable-parquet-vpc-flow-logs.md)  
**Next:** [`02-configure-isolated-data-nacl.md`](./02-configure-isolated-data-nacl.md)

---

## 1. What You Need to Do

In `security-waf.tf`:
1. Create `aws_security_group.tiers` (`for_each = local.security_groups`) for all 8 SGs: `alb`, `frontend`, `backend`, `internal_alb`, `dialer`, `rds_proxy`, `db`, and `vpce`.
2. Attach CIDR ingress (`80`, `443` on `alb`; `443` from `10.0.0.0/16` on `vpce`), chained SG-to-SG ingress (`referenced_security_group_id`), and default egress using standalone **`aws_vpc_security_group_ingress_rule`** and **`aws_vpc_security_group_egress_rule`** resources.

---

## 2. Why We Are Doing It

* **Zero SSH Port `22`:** None of the 8 SGs open port `22`; administrative access routes via SSM Session Manager through `vpce` (`443`).
* **Standalone SG Rule Resources (`hashicorp/aws 5.x` best practice):** Inline `ingress {}` blocks risk circular dependency errors and conflict with standalone rules. Using `aws_vpc_security_group_ingress_rule` lets Terraform modify 1 rule without touching or recreating the Security Group.
* **Strict Tier Chaining:** `Dialer :8080` only trusts `internal_alb`, `Backend :4000` only trusts `alb` + `frontend`, and `DB :5432 / :6379` only trusts `rds_proxy`, `backend`, and `dialer`.

---

## 3. What Will Happen After Doing It

* All 8 stateful firewalls lock traffic strictly between authorized tiers, and `vpc.tf`'s `aws_vpc_endpoint.interface` binds cleanly to `aws_security_group.tiers["vpce"].id`.
