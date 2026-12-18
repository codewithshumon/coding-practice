locals {
  target_groups = {
    frontend = {
      name              = "${var.project_name}-frontend-tg"
      port              = 3000
      health_check_path = "/"
      stickiness        = false
    }
    backend = {
      name              = "${var.project_name}-backend-tg"
      port              = 4000
      health_check_path = "/health"
      stickiness        = true
    }
    dialer = {
      name              = "${var.project_name}-dialer-tg"
      port              = 8080
      health_check_path = "/health"
      stickiness        = false
    }
  }

  asg_tiers = {
    frontend = {
      needs_dialer_ssm = false
    }
    backend = {
      needs_dialer_ssm = true
    }
    dialer = {
      needs_dialer_ssm = false
    }
  }
}

# -----------------------------------------------------------------------------
# 3 Target Groups (Frontend :3000, Backend :4000 Sticky, Dialer :8080)
# -----------------------------------------------------------------------------
resource "aws_lb_target_group" "tiers" {
  for_each = local.target_groups

  name                 = each.value.name
  port                 = each.value.port
  protocol             = "HTTP"
  target_type          = "instance"
  vpc_id               = aws_vpc.main.id
  deregistration_delay = 30

  health_check {
    enabled             = true
    protocol            = "HTTP"
    path                = each.value.health_check_path
    port                = "traffic-port"
    healthy_threshold   = 2
    unhealthy_threshold = 2
    timeout             = 5
    interval            = 15
    matcher             = "200"
  }

  stickiness {
    enabled         = each.value.stickiness
    type            = "lb_cookie"
    cookie_duration = 86400
  }

  tags = {
    Name = each.value.name
    Tier = each.key
  }
}

# -----------------------------------------------------------------------------
# Internal ALB for Go Power Dialer (:8080) + SSM Service Discovery
# -----------------------------------------------------------------------------
resource "aws_lb" "internal" {
  name                       = "${var.project_name}-dialer-internal-alb"
  internal                   = true
  load_balancer_type         = "application"
  security_groups            = [aws_security_group.tiers["internal_alb"].id]
  subnets                    = [for s in aws_subnet.private_app : s.id]
  enable_deletion_protection = false

  tags = {
    Name = "${var.project_name}-dialer-internal-alb"
    Tier = "private-app"
  }
}

resource "aws_lb_listener" "internal_8080" {
  load_balancer_arn = aws_lb.internal.arn
  port              = 8080
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.tiers["dialer"].arn
  }
}

resource "aws_ssm_parameter" "dialer_url" {
  name        = "/${var.project_name}/${var.environment}/dialer-url"
  description = "Internal Dialer ALB endpoint read by NestJS Backend via fetch-secrets.sh"
  type        = "String"
  tier        = "Standard"
  value       = "http://${aws_lb.internal.dns_name}:8080"

  tags = {
    Name = "/${var.project_name}/${var.environment}/dialer-url"
  }
}

# -----------------------------------------------------------------------------
# Public ALB (HTTPS:443 + HTTP:80 Redirect + Path Routing + WAFv2)
# -----------------------------------------------------------------------------
resource "aws_lb" "public" {
  name                       = "${var.project_name}-${var.environment}-alb"
  internal                   = false
  load_balancer_type         = "application"
  security_groups            = [aws_security_group.tiers["alb"].id]
  subnets                    = [for s in aws_subnet.public : s.id]
  idle_timeout               = 60
  enable_deletion_protection = false

  tags = {
    Name = "${var.project_name}-${var.environment}-alb"
    Tier = "public"
  }
}

resource "aws_wafv2_web_acl_association" "public_alb" {
  resource_arn = aws_lb.public.arn
  web_acl_arn  = aws_wafv2_web_acl.alb.arn
}

resource "aws_lb_listener" "public_http" {
  load_balancer_arn = aws_lb.public.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type = "redirect"

    redirect {
      port        = "443"
      protocol    = "HTTPS"
      status_code = "HTTP_301"
    }
  }
}

resource "aws_lb_listener" "public_https" {
  load_balancer_arn = aws_lb.public.arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-TLS13-1-2-2021-06"
  certificate_arn   = var.acm_certificate_arn

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.tiers["frontend"].arn
  }
}

resource "aws_lb_listener_rule" "backend_paths" {
  listener_arn = aws_lb_listener.public_https.arn
  priority     = 10

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.tiers["backend"].arn
  }

  condition {
    path_pattern {
      values = ["/api/v1/*", "/webhooks/*", "/socket.io/*", "/health"]
    }
  }
}

# -----------------------------------------------------------------------------
# 3 Launch Templates (Graviton t4g.micro, IMDSv2 Enforced, KMS EBS, User-Data)
# -----------------------------------------------------------------------------
resource "aws_launch_template" "tiers" {
  for_each = local.asg_tiers

  name_prefix            = "${var.project_name}-${each.key}-lt-"
  image_id               = var.golden_ami_id
  instance_type          = "t4g.micro"
  vpc_security_group_ids = [aws_security_group.tiers[each.key].id]
  update_default_version = true

  iam_instance_profile {
    arn = aws_iam_instance_profile.ec2[each.key].arn
  }

  block_device_mappings {
    device_name = "/dev/sda1"

    ebs {
      volume_size           = 20
      volume_type           = "gp3"
      encrypted             = true
      kms_key_id            = aws_kms_key.main.arn
      delete_on_termination = true
    }
  }

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
    instance_metadata_tags      = "enabled"
  }

  user_data = base64encode(<<-EOF
    #!/usr/bin/env bash
    set -euo pipefail
    BUCKET="${aws_s3_bucket.kms["deploy_artifacts"].bucket}"
    aws s3 cp "s3://$${BUCKET}/${each.key}/bootstrap-instance.sh" /tmp/bootstrap-instance.sh --region "${var.aws_region}"
    chmod +x /tmp/bootstrap-instance.sh
    /tmp/bootstrap-instance.sh "${each.key}" "$${BUCKET}" "${each.key}/bundle.tar.gz"
  EOF
  )

  tag_specifications {
    resource_type = "instance"
    tags = {
      Name = "${var.project_name}-${each.key}"
      Role = each.key
    }
  }

  tag_specifications {
    resource_type = "volume"
    tags = {
      Name = "${var.project_name}-${each.key}-root"
      Role = each.key
    }
  }
}

# -----------------------------------------------------------------------------
# 3 Auto Scaling Groups + CPU 60% Target Tracking (Zero-Downtime Rolling Refresh)
# -----------------------------------------------------------------------------
resource "aws_autoscaling_group" "tiers" {
  for_each = local.asg_tiers

  name                      = "${var.project_name}-${each.key}-asg"
  vpc_zone_identifier       = [for s in aws_subnet.private_app : s.id]
  target_group_arns         = [aws_lb_target_group.tiers[each.key].arn]
  health_check_type         = "ELB"
  health_check_grace_period = 180

  desired_capacity = 1
  min_size         = 1
  max_size         = 3

  launch_template {
    id      = aws_launch_template.tiers[each.key].id
    version = "$Latest"
  }

  instance_refresh {
    strategy = "Rolling"
    preferences {
      min_healthy_percentage = 100
      max_healthy_percentage = 200
      instance_warmup        = 120
    }
  }

  tag {
    key                 = "Name"
    value               = "${var.project_name}-${each.key}"
    propagate_at_launch = true
  }

  tag {
    key                 = "Role"
    value               = each.key
    propagate_at_launch = true
  }

  depends_on = [
    aws_ssm_parameter.dialer_url,
    aws_ssm_parameter.redis_url,
    aws_db_instance.postgres,
    aws_elasticache_replication_group.valkey,
    aws_secretsmanager_secret_version.db,
  ]
}

resource "aws_autoscaling_policy" "cpu" {
  for_each = local.asg_tiers

  name                      = "${var.project_name}-${each.key}-cpu-60"
  autoscaling_group_name    = aws_autoscaling_group.tiers[each.key].name
  policy_type               = "TargetTrackingScaling"
  estimated_instance_warmup = 180

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }
    target_value = 60.0
  }
}
