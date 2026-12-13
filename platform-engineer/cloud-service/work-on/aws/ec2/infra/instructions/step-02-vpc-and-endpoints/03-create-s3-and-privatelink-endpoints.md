# Step 2 — Mini-Step 2.3: Add S3 Gateway & 6 PrivateLink Interface Endpoints (`vpc.tf`)

**Folder:** `instructions/step-02-vpc-and-endpoints/`  
**Target File:** [`../../vpc.tf`](../../vpc.tf) (`L179-L207`)  
**Cost:** S3 Gateway `$0.00/hr`; 6 Interface Endpoints (`~$0.01/hr` per ENI when applied)  
**Previous:** [`02-create-igw-nat-and-route-tables.md`](./02-create-igw-nat-and-route-tables.md)  
**Next:** [`04-enable-parquet-vpc-flow-logs.md`](./04-enable-parquet-vpc-flow-logs.md)

---

## 1. What You Need to Do

Add two VPC endpoint resources to `vpc.tf`:
1. `aws_vpc_endpoint.s3` (`vpc_endpoint_type = "Gateway"`, attached to `aws_route_table.private_app.id`).
2. `aws_vpc_endpoint.interface` (`for_each = toset(["secretsmanager", "ssm", "ssmmessages", "ec2messages", "logs", "monitoring"])`) placed in `private_app` subnets with `private_dns_enabled = true` and `security_group_ids = [aws_security_group.tiers["vpce"].id]`.

---

## 2. Why We Are Doing It

* **S3 Gateway Endpoint (`$0.00`):** Keeps heavy `bundle.tar.gz` and media transfers off the NAT Gateway (`$0.045/GB`), routing directly over the AWS backbone at `$0.00/hr` + `$0.00/GB`.
* **6 PrivateLink Interface Endpoints:** Powers zero-SSH SSM Session Manager (`ssm`, `ssmmessages`, `ec2messages`), Secrets Manager boot hydration (`secretsmanager`), and CloudWatch Agent shipping (`logs`, `monitoring`) privately over `10.0.x.x` ENIs.
* **Cross-File Graph (`T2` → `T3`):** `aws_security_group.tiers["vpce"]` is defined in `security-waf.tf` (`Step 3`), which Terraform links automatically across `.tf` files.

---

## 3. What Will Happen After Doing It

* Private App EC2 instances resolve AWS service domains (e.g. `secretsmanager.us-east-2.amazonaws.com`) straight to private ENI IPs inside `10.0.64.0/18`–`10.0.128.0/19`.
