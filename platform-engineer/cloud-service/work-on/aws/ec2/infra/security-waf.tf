locals {
  security_groups = {
    alb = {
      name        = "${var.project_name}-alb-sg"
      description = "Public ALB allowing HTTP 80 and HTTPS 443 from Internet"
      tier        = "public"
    }
    frontend = {
      name        = "${var.project_name}-frontend-sg"
      description = "Next.js EC2 tier allowing port 3000 from Public ALB only"
      tier        = "private-app"
    }
    backend = {
      name        = "${var.project_name}-backend-sg"
      description = "NestJS EC2 tier allowing port 4000 ONLY from Public ALB and Frontend"
      tier        = "private-app"
    }
    internal_alb = {
      name        = "${var.project_name}-internal-alb-sg"
      description = "Internal ALB for Go Dialer allowing port 8080 ONLY from NestJS Backend"
      tier        = "private-app"
    }
    dialer = {
      name        = "${var.project_name}-dialer-sg"
      description = "Allow port 8080 from voiceseek-internal-alb-sg only; zero SSH"
      tier        = "private-app"
    }
    rds_proxy = {
      name        = "${var.project_name}-rds-proxy-sg"
      description = "Allow PostgreSQL 5432 from backend and dialer EC2 tiers only"
      tier        = "isolated-data"
    }
    db = {
      name        = "${var.project_name}-db-sg"
      description = "Allow PostgreSQL 5432 and Redis 6379 from authorized tiers only"
      tier        = "isolated-data"
    }
    vpce = {
      name        = "${var.project_name}-vpce-sg"
      description = "Allow HTTPS 443 from voiceseek-prod-vpc to Interface Endpoints"
      tier        = "private-app"
    }
  }

  sg_cidr_ingress_rules = {
    alb_http  = { sg = "alb", port = 80, cidr = "0.0.0.0/0", desc = "HTTP redirect to HTTPS" }
    alb_https = { sg = "alb", port = 443, cidr = "0.0.0.0/0", desc = "HTTPS public traffic" }
    vpce_tls  = { sg = "vpce", port = 443, cidr = var.vpc_cidr, desc = "HTTPS from voiceseek-prod-vpc" }
  }

  sg_chained_ingress_rules = {
    fe_from_alb        = { sg = "frontend", port = 3000, src = "alb", desc = "Next.js 3000 from Public ALB" }
    be_from_alb        = { sg = "backend", port = 4000, src = "alb", desc = "NestJS 4000 from Public ALB" }
    be_from_fe         = { sg = "backend", port = 4000, src = "frontend", desc = "NestJS 4000 from Next.js BFF" }
    int_alb_from_be    = { sg = "internal_alb", port = 8080, src = "backend", desc = "Dialer 8080 from NestJS Backend" }
    dialer_from_intalb = { sg = "dialer", port = 8080, src = "internal_alb", desc = "Allow 8080 from Internal ALB" }
    proxy_from_be      = { sg = "rds_proxy", port = 5432, src = "backend", desc = "Allow Postgres 5432 from Backend EC2" }
    proxy_from_dialer  = { sg = "rds_proxy", port = 5432, src = "dialer", desc = "Allow Postgres 5432 from Dialer EC2" }
    db_pg_from_proxy   = { sg = "db", port = 5432, src = "rds_proxy", desc = "Allow Postgres from RDS Proxy" }
    db_pg_from_be      = { sg = "db", port = 5432, src = "backend", desc = "Allow Postgres from Backend EC2" }
    db_pg_from_dialer  = { sg = "db", port = 5432, src = "dialer", desc = "Allow Postgres from Dialer EC2" }
    db_redis_from_be   = { sg = "db", port = 6379, src = "backend", desc = "Allow Redis from Backend EC2" }
    db_redis_from_dlr  = { sg = "db", port = 6379, src = "dialer", desc = "Allow Redis from Dialer EC2" }
  }

  data_nacl_rules = {
    in_pg_2ab       = { egress = false, num = 100, proto = "tcp", from = 5432, to = 5432, cidr = "10.0.64.0/18" }
    in_pg_2c        = { egress = false, num = 110, proto = "tcp", from = 5432, to = 5432, cidr = "10.0.128.0/19" }
    in_redis_2ab    = { egress = false, num = 120, proto = "tcp", from = 6379, to = 6379, cidr = "10.0.64.0/18" }
    in_redis_2c     = { egress = false, num = 130, proto = "tcp", from = 6379, to = 6379, cidr = "10.0.128.0/19" }
    in_data_2ab     = { egress = false, num = 200, proto = "-1", from = null, to = null, cidr = "10.0.160.0/20" }
    in_data_2c      = { egress = false, num = 210, proto = "-1", from = null, to = null, cidr = "10.0.176.0/21" }
    in_ephem_2ab    = { egress = false, num = 300, proto = "tcp", from = 1024, to = 65535, cidr = "10.0.64.0/18" }
    in_ephem_2c     = { egress = false, num = 310, proto = "tcp", from = 1024, to = 65535, cidr = "10.0.128.0/19" }
    out_ephem_2ab   = { egress = true, num = 100, proto = "tcp", from = 1024, to = 65535, cidr = "10.0.64.0/18" }
    out_ephem_2c    = { egress = true, num = 110, proto = "tcp", from = 1024, to = 65535, cidr = "10.0.128.0/19" }
    out_data_2ab    = { egress = true, num = 200, proto = "-1", from = null, to = null, cidr = "10.0.160.0/20" }
    out_data_2c     = { egress = true, num = 210, proto = "-1", from = null, to = null, cidr = "10.0.176.0/21" }
    out_vpce_443_ab = { egress = true, num = 300, proto = "tcp", from = 443, to = 443, cidr = "10.0.64.0/18" }
    out_vpce_443_2c = { egress = true, num = 310, proto = "tcp", from = 443, to = 443, cidr = "10.0.128.0/19" }
  }

  waf_managed_rules = [
    { name = "AWSManagedRulesAmazonIpReputationList", priority = 10, metric = "AWS-AWSManagedRulesAmazonIpReputationList" },
    { name = "AWSManagedRulesKnownBadInputsRuleSet", priority = 30, metric = "AWS-AWSManagedRulesKnownBadInputsRuleSet" },
    { name = "AWSManagedRulesSQLiRuleSet", priority = 40, metric = "AWS-AWSManagedRulesSQLiRuleSet" },
    { name = "AWSManagedRulesCommonRuleSet", priority = 50, metric = "AWS-AWSManagedRulesCommonRuleSet" },
  ]
}

# -----------------------------------------------------------------------------
# 8 Security Groups (Zero SSH, Strict SG-to-SG Chaining)
# -----------------------------------------------------------------------------
resource "aws_security_group" "tiers" {
  for_each = local.security_groups

  name        = each.value.name
  description = each.value.description
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = each.value.name
    Tier = each.value.tier
  }
}

resource "aws_vpc_security_group_ingress_rule" "cidr" {
  for_each = local.sg_cidr_ingress_rules

  security_group_id = aws_security_group.tiers[each.value.sg].id
  description       = each.value.desc
  ip_protocol       = "tcp"
  from_port         = each.value.port
  to_port           = each.value.port
  cidr_ipv4         = each.value.cidr
}

resource "aws_vpc_security_group_ingress_rule" "chained" {
  for_each = local.sg_chained_ingress_rules

  security_group_id            = aws_security_group.tiers[each.value.sg].id
  description                  = each.value.desc
  ip_protocol                  = "tcp"
  from_port                    = each.value.port
  to_port                      = each.value.port
  referenced_security_group_id = aws_security_group.tiers[each.value.src].id
}

resource "aws_vpc_security_group_egress_rule" "all" {
  for_each = local.security_groups

  security_group_id = aws_security_group.tiers[each.key].id
  description       = "Standard outbound traffic"
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

# -----------------------------------------------------------------------------
# Isolated Data Subnet Network ACL (Stateless Defense-in-Depth)
# -----------------------------------------------------------------------------
resource "aws_network_acl" "data" {
  vpc_id     = aws_vpc.main.id
  subnet_ids = [for s in aws_subnet.data : s.id]

  tags = {
    Name = "${var.project_name}-${var.environment}-data-nacl"
    Tier = "isolated-data"
  }
}

resource "aws_network_acl_rule" "data" {
  for_each = local.data_nacl_rules

  network_acl_id = aws_network_acl.data.id
  rule_number    = each.value.num
  egress         = each.value.egress
  protocol       = each.value.proto
  rule_action    = "allow"
  cidr_block     = each.value.cidr
  from_port      = each.value.from
  to_port        = each.value.to
}

# -----------------------------------------------------------------------------
# AWS WAFv2 Regional Web ACL (Attached to Public ALB in T6 alb-asg.tf)
# -----------------------------------------------------------------------------
resource "aws_wafv2_web_acl" "alb" {
  name        = "${var.project_name}-${var.environment}-waf"
  description = "Layer-7 OWASP, SQLi, bad inputs, IP reputation, and rate limiting for VoiceSeek Public ALB"
  scope       = "REGIONAL"

  default_action {
    allow {}
  }

  dynamic "rule" {
    for_each = local.waf_managed_rules
    content {
      name     = "AWS-${rule.value.name}"
      priority = rule.value.priority

      override_action {
        none {}
      }

      statement {
        managed_rule_group_statement {
          vendor_name = "AWS"
          name        = rule.value.name
        }
      }

      visibility_config {
        cloudwatch_metrics_enabled = true
        metric_name                = rule.value.metric
        sampled_requests_enabled   = true
      }
    }
  }

  # Rate-limit normal traffic (1,500 req / 5 min per IP) while excluding /webhooks/
  rule {
    name     = "${var.project_name}-rate-limit-1500"
    priority = 20

    action {
      block {}
    }

    statement {
      rate_based_statement {
        limit              = 1500
        aggregate_key_type = "IP"

        scope_down_statement {
          not_statement {
            statement {
              byte_match_statement {
                positional_constraint = "STARTS_WITH"
                search_string         = "/webhooks/"

                field_to_match {
                  uri_path {}
                }

                text_transformation {
                  priority = 0
                  type     = "NONE"
                }
              }
            }
          }
        }
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "${var.project_name}-rate-limit-1500"
      sampled_requests_enabled   = true
    }
  }

  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = "${var.project_name}-${var.environment}-waf"
    sampled_requests_enabled   = true
  }

  tags = {
    Name = "${var.project_name}-${var.environment}-waf"
  }
}
