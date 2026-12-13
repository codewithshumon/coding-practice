# Step 3 — Mini-Step 3.2: Configure Stateless Isolated Data NACL (`security-waf.tf`)

**Folder:** `instructions/step-03-security-waf-and-cli-check/`  
**Target File:** [`../../security-waf.tf`](../../security-waf.tf) (`L65-L80`, `L139-L165`)  
**Cost:** `$0.00`  
**Previous:** [`01-create-eight-chained-security-groups.md`](./01-create-eight-chained-security-groups.md)  
**Next:** [`03-create-regional-waf-web-acl.md`](./03-create-regional-waf-web-acl.md)

---

## 1. What You Need to Do

Add `aws_network_acl.data` attached to `[for s in aws_subnet.data : s.id]`, plus `aws_network_acl_rule.data` (`for_each = local.data_nacl_rules`) defining 8 Inbound and 6 Outbound rules (`100`–`310`):
* Inbound `5432` & `6379` from `10.0.64.0/18` (`2a+2b`) + `10.0.128.0/19` (`2c`)
* Inbound & Outbound `All (-1)` within Data Subnets (`10.0.160.0/20`, `10.0.176.0/21`)
* Inbound & Outbound ephemeral `1024-65535` + Outbound `443` to Private App CIDRs (`10.0.64.0/18` & `10.0.128.0/19`).

---

## 2. Why We Are Doing It

* **Defense-in-Depth:** Even if someone accidentally changes a Security Group rule later, the subnet-level NACL implicit `* DENY` blocks Public Subnets (`10.0.0.0/18`) and the Internet (`0.0.0.0/0`).
* **Stateless Ephemeral Return Rules (`1024-65535`):** Unlike Security Groups, NACLs are stateless — forgetting outbound `1024-65535` drops every PostgreSQL/Valkey response packet!
* **Covering Both `2a+2b` (`10.0.64.0/18`) AND `2c` (`10.0.128.0/19`):** Ensures instances running in AZ `2c` can still query RDS and Valkey cleanly.

---

## 3. What Will Happen After Doing It

* All 3 Isolated Data Subnets drop any packet not originating from authorized Private App or Data CIDR blocks.
