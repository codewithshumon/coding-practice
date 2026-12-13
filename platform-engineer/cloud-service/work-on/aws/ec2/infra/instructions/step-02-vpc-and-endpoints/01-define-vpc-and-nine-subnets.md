# Step 2 — Mini-Step 2.1: Define 3-Tier VPC & 9 `for_each` Subnets (`vpc.tf`)

**Folder:** `instructions/step-02-vpc-and-endpoints/`  
**Target File:** [`../../vpc.tf`](../../vpc.tf) (`L1-L92`)  
**Cost:** `$0.00` (VPC and Subnets themselves are free in AWS)  
**Previous:** [`../step-01-scaffold-providers-and-variables/04-define-variables-and-tfvars-example.md`](../step-01-scaffold-providers-and-variables/04-define-variables-and-tfvars-example.md)  
**Next:** [`02-create-igw-nat-and-route-tables.md`](./02-create-igw-nat-and-route-tables.md)

---

## 1. What You Need to Do

In `vpc.tf`:
1. Define `locals` maps for `public_subnets` (`/20`), `private_app_subnets` (`/19`), and `data_subnets` (`/21`) indexed `"2a"`, `"2b"`, `"2c"` (`az_index = 0..2`).
2. Create `aws_vpc.main` (`cidr_block = var.vpc_cidr`, `enable_dns_support = true`, `enable_dns_hostnames = true`).
3. Create 3 `aws_subnet` resources (`public`, `private_app`, `data`) using `for_each` and `local.az_names[each.value.az_index]`.

---

## 2. Why We Are Doing It

* **`enable_dns_hostnames = true` (CRITICAL):** Terraform's `aws_vpc` defaults this to **`false`** (unlike AWS Console!). Without it, PrivateLink Interface Endpoints (`private_dns_enabled = true`) fail immediately on `apply`.
* **`for_each` Maps Over `count`:** Keying subnets by `"2a"`, `"2b"`, `"2c"` prevents list-index shifts from accidentally destroying live subnets if one AZ entry is ever added/removed.
* **3-Tier CIDR Buffer:** Leaves `10.0.48.0/20` buffer between Public (`/20`) and Private App (`/19`) subnets for clean NACL/routing CIDR boundaries.

---

## 3. What Will Happen After Doing It

* Terraform provisions 1 isolated `10.0.0.0/16` VPC and 9 AZ-distributed subnets (`Public` with auto public IP, `Private App` & `Isolated Data` with zero public IPs).
