# Step 2 — Mini-Step 2.2: Create IGW, NAT Gateway, EIP & 3 Route Tables

**Folder:** `instructions/step-02-vpc-and-subnets/`  
**Target File:** `../../vpc.tf`  
**Cost:** `~$0.045/hr` for 1 NAT Gateway + EIP while running (0 when destroyed)  
**Previous:** [`01-define-vpc-and-nine-subnets.md`](./01-define-vpc-and-nine-subnets.md)  
**Next:** [`03-create-s3-endpoint-and-flow-logs.md`](./03-create-s3-endpoint-and-flow-logs.md)

---

## 1. What You Need to Do

Add to `vpc.tf`:
* `aws_internet_gateway.this` attached to `aws_vpc.this`
* `aws_eip.nat` + **1 single-AZ `aws_nat_gateway.this`** placed in the first public subnet (`us-east-2a`)
* **3 Route Tables:**
  * `public` → `0.0.0.0/0` to IGW (associated with 3 public subnets)
  * `private_app` → `0.0.0.0/0` to NAT GW (associated with 3 private-app subnets)
  * `data_isolated` → **local VPC route only** (zero internet route, associated with 3 isolated data subnets)

---

## 2. Why We Are Doing It

* **1 NAT GW vs 3 NAT GWs:** Lab/portfolio saves `~$65/mo` using 1 NAT GW (`~$32/mo`). For strict multi-AZ production HA, convert `aws_nat_gateway` to `for_each` (1 per AZ).
* **Isolated Data Tier:** RDS and Valkey literally have no route to or from the internet — defense in depth even if a Security Group is misconfigured.

---

## 3. What Will Happen After Doing It

* Private EKS nodes pull ECR images, call AWS APIs, and download npm/Go packages outbound via NAT GW while remaining unreachable directly from the internet.
