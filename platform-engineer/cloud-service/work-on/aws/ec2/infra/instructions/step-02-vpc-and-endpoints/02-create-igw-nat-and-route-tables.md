# Step 2 — Mini-Step 2.2: Create IGW, NAT Gateway & 3 Route Tables (`vpc.tf`)

**Folder:** `instructions/step-02-vpc-and-endpoints/`  
**Target File:** [`../../vpc.tf`](../../vpc.tf) (`L94-L177`)  
**Cost:** NAT Gateway `$0.045/hr` (`~$32.85/mo` when applied; `$0.00` local code)  
**Previous:** [`01-define-vpc-and-nine-subnets.md`](./01-define-vpc-and-nine-subnets.md)  
**Next:** [`03-create-s3-and-privatelink-endpoints.md`](./03-create-s3-and-privatelink-endpoints.md)

---

## 1. What You Need to Do

Add routing resources to `vpc.tf`:
1. `aws_internet_gateway.main` attached to `aws_vpc.main.id`.
2. `aws_eip.nat` (`domain = "vpc"`) + `aws_nat_gateway.main` placed in `aws_subnet.public["2a"].id` with `depends_on = [aws_internet_gateway.main]`.
3. Three `aws_route_table` blocks (`public` → `0.0.0.0/0` IGW, `private_app` → `0.0.0.0/0` NAT GW, `data` → local `10.0.0.0/16` ONLY) + `aws_route_table_association` (`for_each`) for all 9 subnets.

---

## 2. Why We Are Doing It

* **`depends_on = [aws_internet_gateway.main]`:** AWS requires the VPC's IGW to be attached before creating or tearing down a Public NAT Gateway using an EIP — `depends_on` eliminates intermittent race failures during `apply` and `destroy`.
* **Explicit `data` Route Table:** Even though the VPC Main Route Table has local-only routing, binding all 3 Data Subnets explicitly to `aws_route_table.data` guarantees zero unassociated subnets ever inherit an accidental public route.

---

## 3. What Will Happen After Doing It

* Public ALB & NAT Gateway reach the internet directly; Private App EC2s make outbound calls (Twilio, OpenAI, apt) securely through NAT GW; Isolated Data tier stays 100% air-gapped from `0.0.0.0/0`.
