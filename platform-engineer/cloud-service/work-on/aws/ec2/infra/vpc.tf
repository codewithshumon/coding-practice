locals {
  az_names = data.aws_availability_zones.available.names

  public_subnets = {
    "2a" = { cidr = "10.0.0.0/20", az_index = 0 }
    "2b" = { cidr = "10.0.16.0/20", az_index = 1 }
    "2c" = { cidr = "10.0.32.0/20", az_index = 2 }
  }

  private_app_subnets = {
    "2a" = { cidr = "10.0.64.0/19", az_index = 0 }
    "2b" = { cidr = "10.0.96.0/19", az_index = 1 }
    "2c" = { cidr = "10.0.128.0/19", az_index = 2 }
  }

  data_subnets = {
    "2a" = { cidr = "10.0.160.0/21", az_index = 0 }
    "2b" = { cidr = "10.0.168.0/21", az_index = 1 }
    "2c" = { cidr = "10.0.176.0/21", az_index = 2 }
  }

  interface_endpoints = toset([
    "secretsmanager",
    "ssm",
    "ssmmessages",
    "ec2messages",
    "logs",
    "monitoring",
  ])
}

# -----------------------------------------------------------------------------
# VPC (DNS hostnames MUST be true for PrivateLink Interface Endpoints)
# -----------------------------------------------------------------------------
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "${var.project_name}-${var.environment}-vpc"
  }
}

# -----------------------------------------------------------------------------
# 9 Subnets Across 3 Availability Zones (Public / Private App / Isolated Data)
# -----------------------------------------------------------------------------
resource "aws_subnet" "public" {
  for_each = local.public_subnets

  vpc_id                  = aws_vpc.main.id
  cidr_block              = each.value.cidr
  availability_zone       = local.az_names[each.value.az_index]
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.project_name}-${var.environment}-public-${each.key}"
    Tier = "public"
  }
}

resource "aws_subnet" "private_app" {
  for_each = local.private_app_subnets

  vpc_id                  = aws_vpc.main.id
  cidr_block              = each.value.cidr
  availability_zone       = local.az_names[each.value.az_index]
  map_public_ip_on_launch = false

  tags = {
    Name = "${var.project_name}-${var.environment}-private-app-${each.key}"
    Tier = "private-app"
  }
}

resource "aws_subnet" "data" {
  for_each = local.data_subnets

  vpc_id                  = aws_vpc.main.id
  cidr_block              = each.value.cidr
  availability_zone       = local.az_names[each.value.az_index]
  map_public_ip_on_launch = false

  tags = {
    Name = "${var.project_name}-${var.environment}-data-${each.key}"
    Tier = "isolated-data"
  }
}

# -----------------------------------------------------------------------------
# Internet Gateway & NAT Gateway (1 Public NAT GW in AZ 2a)
# -----------------------------------------------------------------------------
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${var.project_name}-${var.environment}-igw"
  }
}

resource "aws_eip" "nat" {
  domain = "vpc"

  tags = {
    Name = "${var.project_name}-${var.environment}-nat-eip-2a"
  }
}

resource "aws_nat_gateway" "main" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public["2a"].id

  tags = {
    Name = "${var.project_name}-${var.environment}-nat-2a"
  }

  depends_on = [aws_internet_gateway.main]
}

# -----------------------------------------------------------------------------
# 3-Tier Route Tables & Explicit Subnet Associations
# -----------------------------------------------------------------------------
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = {
    Name = "${var.project_name}-${var.environment}-public-rt"
  }
}

resource "aws_route_table_association" "public" {
  for_each = local.public_subnets

  subnet_id      = aws_subnet.public[each.key].id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table" "private_app" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.main.id
  }

  tags = {
    Name = "${var.project_name}-${var.environment}-private-app-rt"
  }
}

resource "aws_route_table_association" "private_app" {
  for_each = local.private_app_subnets

  subnet_id      = aws_subnet.private_app[each.key].id
  route_table_id = aws_route_table.private_app.id
}

# Isolated Data RT has ONLY the implicit local VPC route (zero 0.0.0.0/0 egress)
resource "aws_route_table" "data" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${var.project_name}-${var.environment}-data-rt"
  }
}

resource "aws_route_table_association" "data" {
  for_each = local.data_subnets

  subnet_id      = aws_subnet.data[each.key].id
  route_table_id = aws_route_table.data.id
}

# -----------------------------------------------------------------------------
# VPC Endpoints: S3 Gateway ($0/hr) + 6 PrivateLink Interface Endpoints
# -----------------------------------------------------------------------------
resource "aws_vpc_endpoint" "s3" {
  vpc_id            = aws_vpc.main.id
  service_name      = "com.amazonaws.${var.aws_region}.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = [aws_route_table.private_app.id]

  tags = {
    Name = "${var.project_name}-${var.environment}-s3-vpce"
  }
}

# Note: aws_security_group.tiers["vpce"] is defined in Mini-Step T3 (security-waf.tf)
resource "aws_vpc_endpoint" "interface" {
  for_each = local.interface_endpoints

  vpc_id              = aws_vpc.main.id
  service_name        = "com.amazonaws.${var.aws_region}.${each.key}"
  vpc_endpoint_type   = "Interface"
  subnet_ids          = [for s in aws_subnet.private_app : s.id]
  security_group_ids  = [aws_security_group.tiers["vpce"].id]
  private_dns_enabled = true

  tags = {
    Name = "${var.project_name}-${var.environment}-${each.key}-vpce"
  }
}

# -----------------------------------------------------------------------------
# VPC Flow Logs → SSE-S3 Bucket (Parquet, Hourly Partitioned, 30-Day Expiry)
# -----------------------------------------------------------------------------
resource "aws_s3_bucket" "vpc_flow_logs" {
  bucket = "${var.project_name}-${var.environment}-vpc-flow-logs-${data.aws_caller_identity.current.account_id}"

  tags = {
    Name    = "${var.project_name}-${var.environment}-vpc-flow-logs"
    Purpose = "vpc-flow-logs"
  }
}

resource "aws_s3_bucket_public_access_block" "vpc_flow_logs" {
  bucket = aws_s3_bucket.vpc_flow_logs.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "vpc_flow_logs" {
  bucket = aws_s3_bucket.vpc_flow_logs.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "vpc_flow_logs" {
  bucket = aws_s3_bucket.vpc_flow_logs.id

  rule {
    id     = "expire-flow-logs-30d"
    status = "Enabled"

    filter {}

    expiration {
      days = 30
    }
  }
}

resource "aws_flow_log" "vpc" {
  vpc_id                   = aws_vpc.main.id
  log_destination_type     = "s3"
  log_destination          = aws_s3_bucket.vpc_flow_logs.arn
  traffic_type             = "ALL"
  max_aggregation_interval = 60

  destination_options {
    file_format        = "parquet"
    per_hour_partition = true
  }

  tags = {
    Name = "${var.project_name}-${var.environment}-vpc-flow-logs"
  }

  depends_on = [aws_s3_bucket_public_access_block.vpc_flow_logs]
}
