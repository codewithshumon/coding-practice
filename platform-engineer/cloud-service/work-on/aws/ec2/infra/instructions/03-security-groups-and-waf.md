# Mini-Step T3: Chained Security Groups, Isolated Data NACL & AWS WAFv2

**Track:** Traditional EC2 Without Docker — Terraform IaC Blueprint (`ec2/infra/`)  
**Mini-Step:** `T3` of `T7`  
**Code Locations (Kept in Sync):**
- `/mnt/D/acoscale-company/voiceseek/infra/security-waf.tf`
- `/mnt/D/coding-practice/platform-engineer/cloud-service/work-on/aws/ec2/infra/security-waf.tf`  
**Previous:** [`02-vpc-subnets-nat-and-endpoints.md`](./02-vpc-subnets-nat-and-endpoints.md)  
**Next:** `04-iam-kms-and-secrets.md` (`iam-kms-secrets.tf`)

---

## Quick Reference Table (`security-waf.tf` Resources)

| Resource Block | What It Provisions | Key Production Practice |
|---|---|---|
| `aws_security_group.tiers` (`for_each`) | All 8 SGs: `alb`, `frontend`, `backend`, `internal_alb`, `dialer`, `rds_proxy`, `db`, `vpce` | **Zero SSH port `22`** anywhere; shell access uses SSM Session Manager via PrivateLink (`vpce` SG `443`). |
| `aws_vpc_security_group_ingress_rule` (`cidr` & `chained`) | Standalone SG rules linking tiers strictly by `referenced_security_group_id` | Recommended AWS provider `5.x` pattern: avoids inline rule cycles and avoids recreating an SG when 1 rule changes. |
| `aws_vpc_security_group_egress_rule.all` | Default `0.0.0.0/0` egress per SG | Explicit standalone egress rule prevents Terraform from wiping default AWS egress rules unexpectedly. |
| `aws_network_acl.data` + `aws_network_acl_rule.data` | Stateless Data NACL + 8 Inbound & 6 Outbound rules attached to the 3 Data Subnets | Explicitly opens `1024-65535` ephemeral return ports to `10.0.64.0/18` (`2a+2b`) **and** `10.0.128.0/19` (`2c`); blocks Public Subnets & Internet (`* DENY`). |
| `aws_wafv2_web_acl.alb` | Regional WAFv2 ACL with 4 AWS Managed Rule Groups + custom Rate Limit (`1,500 req / 5 min`) | Uses `not_statement` on `/webhooks/` so Twilio/Telnyx/Stripe burst callbacks are never blocked by IP rate limiting; `AmazonIpReputationList` runs first (priority `10`). |

---

## Deep Dive: Key Security & Terraform Patterns

1. **Why Wait — Does `vpc.tf` Reference `vpce`?**
   - Wait: in `vpc.tf` (`T2`), we referenced `aws_security_group.vpce.id`. Now that we unified all 8 SGs inside `aws_security_group.tiers` using `for_each`, `aws_security_group.tiers["vpce"].id` is the exact resource address — let's update that single line in `vpc.tf` so `vpc.tf` + `security-waf.tf` stay 100% consistent!
2. **Why Standalone `aws_vpc_security_group_ingress_rule` Instead of Inline `ingress {}`?**
   - HashiCorp officially deprecated mixing inline `ingress` blocks with standalone `aws_security_group_rule` resources because they overwrite each other. Standalone `aws_vpc_security_group_ingress_rule` gives clean `for_each` maps and eliminates circular SG dependency errors.
3. **Why `scope_down_statement` → `not_statement` on `/webhooks/`?**
   - During a 500-call campaign burst, Twilio/Telnyx can fire `> 1,500` webhook callbacks from one IP inside 5 minutes. `not_statement` exempts `/webhooks/` from the rate-based IP counter while still passing `/webhooks/` through SQLi / Known Bad Inputs checks and NestJS HMAC signature verification.
4. **Why Both `10.0.64.0/18` and `10.0.128.0/19` in the Data NACL?**
   - Private App `2a` (`10.0.64.0/19`) + `2b` (`10.0.96.0/19`) summarize to `10.0.64.0/18`, while `2c` (`10.0.128.0/19`) is separate — omitting `2c` would silently drop RDS/Redis queries from AZ `2c`!
