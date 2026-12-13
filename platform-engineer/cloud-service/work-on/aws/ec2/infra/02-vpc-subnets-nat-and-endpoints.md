# Mini-Step T2: 3-Tier VPC, 9 Subnets, IGW, NAT Gateway, Route Tables & Endpoints

**Track:** Traditional EC2 Without Docker — Terraform IaC Blueprint (`ec2/infra/`)  
**Mini-Step:** `T2` of `T7`  
**Code Locations (Kept in Sync):**
- `/mnt/D/acoscale-company/voiceseek/infra/vpc.tf`
- `/mnt/D/coding-practice/platform-engineer/cloud-service/work-on/aws/ec2/infra/vpc.tf`  
**Previous:** [`01-providers-backend-and-variables.md`](./01-providers-backend-and-variables.md)  
**Next:** `03-security-groups-and-waf.md` (`security-waf.tf`)

---

## Quick Reference Table (`vpc.tf` Resources)

| Resource Block | What It Provisions | Key Production Practice |
|---|---|---|
| `aws_vpc.main` | `10.0.0.0/16` VPC with DNS support + DNS hostnames enabled | `enable_dns_hostnames` defaults to **`false`** in Terraform — setting `true` is mandatory for PrivateLink `private_dns_enabled = true`. |
| `aws_subnet.public` (`for_each`) | 3 Public Subnets (`10.0.0.0/20`, `10.0.16.0/20`, `10.0.32.0/20`) | Leaves `10.0.48.0/20` as buffer; `map_public_ip_on_launch = true` for public ALB & NAT GW. |
| `aws_subnet.private_app` (`for_each`) | 3 Private App Subnets (`10.0.64.0/19`, `10.0.96.0/19`, `10.0.128.0/19`) | Zero public IPs (`8,192` IPs per AZ) for EC2 Dialer, Backend, Frontend & Internal ALB. |
| `aws_subnet.data` (`for_each`) | 3 Isolated Data Subnets (`10.0.160.0/21`, `10.0.168.0/21`, `10.0.176.0/21`) | Strictly isolated subnet tier for RDS PostgreSQL & ElastiCache Valkey. |
| `aws_internet_gateway.main` + `aws_eip.nat` + `aws_nat_gateway.main` | 1 IGW + 1 Elastic IP + 1 Public NAT Gateway in AZ `2a` | `depends_on = [aws_internet_gateway.main]` prevents AWS race conditions on creation/teardown. |
| `aws_route_table.public` / `private_app` / `data` | 3 Route Tables + `aws_route_table_association` (`for_each`) | Public → IGW, Private App → NAT GW, Isolated Data → **local VPC only** (no `0.0.0.0/0` route, zero unassociated subnets left on Main RT). |
| `aws_vpc_endpoint.s3` | S3 **Gateway** Endpoint attached to `private_app` RT | **`$0.00/hr` + `$0.00/GB`** — keeps `bundle.tar.gz` and S3 media downloads off the NAT Gateway! |
| `aws_vpc_endpoint.interface` (`for_each`) | 6 PrivateLink Interface Endpoints (`secretsmanager`, `ssm`, `ssmmessages`, `ec2messages`, `logs`, `monitoring`) | Uses `private_dns_enabled = true` and `aws_security_group.vpce` (created in `T3` `security-waf.tf`). |
| `aws_s3_bucket.vpc_flow_logs` + `aws_flow_log.vpc` | SSE-S3 Flow Logs bucket (30-day expiry) + Parquet hourly `ALL` Flow Log | Uses **`AES256` (SSE-S3)** instead of KMS to avoid extra KMS grants/charges on high-frequency log writes; Parquet saves Athena query cost. |

---

## Deep Dive: Terraform Techniques Used in `vpc.tf`

1. **`locals` + `for_each` Instead of Copy-Pasting 9 Subnet Blocks:**
   - Instead of writing 9 separate `resource "aws_subnet"` blocks and 9 `aws_route_table_association` blocks, `locals` defines 3 clean CIDR maps (`public_subnets`, `private_app_subnets`, `data_subnets`) and loops with `for_each`.
   - Why `for_each` over `count`? Removing `"2b"` from a `count` list shifts index `2` to index `1` and **forces Terraform to destroy/recreate healthy subnets**! `for_each` keys (`"2a"`, `"2b"`, `"2c"`) keep existing resources untouched.
2. **Dynamic AZ Lookup via `data.aws_availability_zones.available`:**
   - `local.az_names[each.value.az_index]` resolves `us-east-2a`, `us-east-2b`, `us-east-2c` automatically from `providers.tf` without hardcoding AZ strings.
3. **Cross-File Resource Reference (`T2` → `T3`):**
   - `aws_vpc_endpoint.interface` references `aws_security_group.vpce.id`, which we will create next in **Mini-Step `T3` (`security-waf.tf`)**. Terraform evaluates all `.tf` files in the directory as a single dependency graph!
