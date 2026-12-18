locals {
  account_id = data.aws_caller_identity.current.account_id

  deploy_bucket_arn = "arn:aws:s3:::${var.project_name}-${var.environment}-deploy-artifacts-${local.account_id}"
  media_bucket_arn  = "arn:aws:s3:::${var.project_name}-${var.environment}-media-${local.account_id}"

  ec2_tiers = {
    frontend = {
      description   = "Least-privilege EC2 Instance Profile for Next.js Frontend (SSM + CloudWatch + frontend/* deploy + frontend/* SSM)"
      deploy_prefix = "frontend/*"
      ssm_arns = [
        "arn:aws:ssm:${var.aws_region}:${local.account_id}:parameter/${var.project_name}/${var.environment}/frontend/*",
      ]
      media_actions = []
      secret_arns   = []
      kms_via_services = [
        "s3.${var.aws_region}.amazonaws.com",
        "ec2.${var.aws_region}.amazonaws.com",
      ]
    }
    backend = {
      description   = "Least-privilege EC2 Instance Profile for NestJS Backend (SSM + CloudWatch + backend/* deploy + Media S3 + all voiceseek/prod/* Secrets)"
      deploy_prefix = "backend/*"
      ssm_arns = [
        "arn:aws:ssm:${var.aws_region}:${local.account_id}:parameter/${var.project_name}/${var.environment}/*",
      ]
      media_actions = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
      secret_arns = [
        "arn:aws:secretsmanager:${var.aws_region}:${local.account_id}:secret:${var.project_name}/${var.environment}/*",
      ]
      kms_via_services = [
        "s3.${var.aws_region}.amazonaws.com",
        "secretsmanager.${var.aws_region}.amazonaws.com",
        "ec2.${var.aws_region}.amazonaws.com",
      ]
    }
    dialer = {
      description   = "Least-privilege EC2 Instance Profile for Go Dialer (SSM + CloudWatch + dialer/* deploy + Media R/W + db & telephony Secrets)"
      deploy_prefix = "dialer/*"
      ssm_arns = [
        "arn:aws:ssm:${var.aws_region}:${local.account_id}:parameter/${var.project_name}/${var.environment}/*",
      ]
      media_actions = ["s3:GetObject", "s3:PutObject"]
      secret_arns = [
        "arn:aws:secretsmanager:${var.aws_region}:${local.account_id}:secret:${var.project_name}/${var.environment}/db*",
        "arn:aws:secretsmanager:${var.aws_region}:${local.account_id}:secret:${var.project_name}/${var.environment}/telephony*",
      ]
      kms_via_services = [
        "s3.${var.aws_region}.amazonaws.com",
        "secretsmanager.${var.aws_region}.amazonaws.com",
        "ec2.${var.aws_region}.amazonaws.com",
      ]
    }
  }

  managed_ec2_policies = {
    ssm        = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
    cloudwatch = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
  }

  ec2_managed_attachments = {
    for pair in setproduct(keys(local.ec2_tiers), keys(local.managed_ec2_policies)) :
    "${pair[0]}-${pair[1]}" => {
      tier       = pair[0]
      policy_arn = local.managed_ec2_policies[pair[1]]
    }
  }

  ssm_app_parameters = {
    cors_origin = {
      name        = "/${var.project_name}/${var.environment}/cors-origin"
      description = "Allowed CORS origin for VoiceSeek NestJS API"
      value       = "https://${var.domain_name}"
    }
    dialer_concurrency = {
      name        = "/${var.project_name}/${var.environment}/dialer-concurrency"
      description = "Max concurrent dialer calls per instance"
      value       = "50"
    }
    log_level = {
      name        = "/${var.project_name}/${var.environment}/log-level"
      description = "Runtime log verbosity (info/debug/warn)"
      value       = "info"
    }
    frontend_api_url = {
      name        = "/${var.project_name}/${var.environment}/frontend/api-url"
      description = "Public HTTPS origin used by Next.js frontend"
      value       = "https://${var.domain_name}"
    }
  }
}

# -----------------------------------------------------------------------------
# KMS Customer-Managed Key (Annual Rotation + ASG Service-Linked Role Grant)
# -----------------------------------------------------------------------------
data "aws_iam_policy_document" "kms" {
  statement {
    sid       = "EnableIAMUserPermissions"
    effect    = "Allow"
    actions   = ["kms:*"]
    resources = ["*"]

    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${local.account_id}:root"]
    }
  }

  # Required so EC2 Auto Scaling can launch instances using a KMS-encrypted Golden AMI
  statement {
    sid    = "AllowASGServiceLinkedRoleUseOfKey"
    effect = "Allow"
    actions = [
      "kms:Encrypt",
      "kms:Decrypt",
      "kms:ReEncrypt*",
      "kms:GenerateDataKey*",
      "kms:DescribeKey",
    ]
    resources = ["*"]

    principals {
      type = "AWS"
      identifiers = [
        "arn:aws:iam::${local.account_id}:role/aws-service-role/autoscaling.amazonaws.com/AWSServiceRoleForAutoScaling",
      ]
    }
  }

  statement {
    sid       = "AllowASGAttachmentOfPersistentResources"
    effect    = "Allow"
    actions   = ["kms:CreateGrant"]
    resources = ["*"]

    principals {
      type = "AWS"
      identifiers = [
        "arn:aws:iam::${local.account_id}:role/aws-service-role/autoscaling.amazonaws.com/AWSServiceRoleForAutoScaling",
      ]
    }

    condition {
      test     = "Bool"
      variable = "kms:GrantIsForAWSResource"
      values   = ["true"]
    }
  }
}

resource "aws_kms_key" "main" {
  description             = "VoiceSeek CMK for RDS, ElastiCache, EBS Golden AMIs, S3 buckets, and Secrets Manager"
  deletion_window_in_days = 7
  enable_key_rotation     = true
  policy                  = data.aws_iam_policy_document.kms.json

  tags = {
    Name = "${var.project_name}-${var.environment}-kms"
  }
}

resource "aws_kms_alias" "main" {
  name          = "alias/${var.project_name}-${var.environment}-kms"
  target_key_id = aws_kms_key.main.key_id
}

# -----------------------------------------------------------------------------
# 3 Least-Privilege EC2 IAM Roles, Instance Profiles & Scoped Policies
# -----------------------------------------------------------------------------
data "aws_iam_policy_document" "ec2_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "ec2" {
  for_each = local.ec2_tiers

  name               = "${var.project_name}-${each.key}-ec2-role"
  description        = each.value.description
  assume_role_policy = data.aws_iam_policy_document.ec2_assume_role.json

  tags = {
    Name = "${var.project_name}-${each.key}-ec2-role"
    Tier = each.key
  }
}

resource "aws_iam_instance_profile" "ec2" {
  for_each = local.ec2_tiers

  name = "${var.project_name}-${each.key}-ec2-profile"
  role = aws_iam_role.ec2[each.key].name
}

resource "aws_iam_role_policy_attachment" "ec2_managed" {
  for_each = local.ec2_managed_attachments

  role       = aws_iam_role.ec2[each.value.tier].name
  policy_arn = each.value.policy_arn
}

data "aws_iam_policy_document" "ec2_scoped" {
  for_each = local.ec2_tiers

  statement {
    sid       = "ReadTierDeployArtifacts"
    effect    = "Allow"
    actions   = ["s3:GetObject"]
    resources = ["${local.deploy_bucket_arn}/${each.value.deploy_prefix}"]
  }

  statement {
    sid       = "ListTierDeployArtifacts"
    effect    = "Allow"
    actions   = ["s3:ListBucket"]
    resources = [local.deploy_bucket_arn]

    condition {
      test     = "StringLike"
      variable = "s3:prefix"
      values   = [each.value.deploy_prefix]
    }
  }

  statement {
    sid       = "ReadScopedSSMParameters"
    effect    = "Allow"
    actions   = ["ssm:GetParameter", "ssm:GetParameters", "ssm:GetParametersByPath"]
    resources = each.value.ssm_arns
  }

  dynamic "statement" {
    for_each = length(each.value.media_actions) > 0 ? [1] : []
    content {
      sid       = "AccessMediaBucketObjects"
      effect    = "Allow"
      actions   = each.value.media_actions
      resources = ["${local.media_bucket_arn}/*"]
    }
  }

  dynamic "statement" {
    for_each = length(each.value.media_actions) > 0 ? [1] : []
    content {
      sid       = "ListMediaBucket"
      effect    = "Allow"
      actions   = ["s3:ListBucket"]
      resources = [local.media_bucket_arn]
    }
  }

  dynamic "statement" {
    for_each = length(each.value.secret_arns) > 0 ? [1] : []
    content {
      sid       = "ReadScopedSecretsManager"
      effect    = "Allow"
      actions   = ["secretsmanager:GetSecretValue", "secretsmanager:DescribeSecret"]
      resources = each.value.secret_arns
    }
  }

  statement {
    sid    = "UseCMKViaAuthorizedServicesOnly"
    effect = "Allow"
    actions = [
      "kms:Decrypt",
      "kms:GenerateDataKey",
      "kms:GenerateDataKeyWithoutPlaintext",
    ]
    resources = [aws_kms_key.main.arn]

    condition {
      test     = "StringEquals"
      variable = "kms:ViaService"
      values   = each.value.kms_via_services
    }
  }
}

resource "aws_iam_role_policy" "ec2_scoped" {
  for_each = local.ec2_tiers

  name   = "${var.project_name}-${each.key}-scoped-policy"
  role   = aws_iam_role.ec2[each.key].id
  policy = data.aws_iam_policy_document.ec2_scoped[each.key].json
}

# -----------------------------------------------------------------------------
# AWS Secrets Manager Containers (Values Populated Out-of-Band, Never in Git!)
# Note: voiceseek/prod/db is created in T5 (storage-data.tf) alongside RDS.
# -----------------------------------------------------------------------------
resource "aws_secretsmanager_secret" "app" {
  for_each = toset(["jwt", "telephony"])

  name                    = "${var.project_name}/${var.environment}/${each.key}"
  description             = "VoiceSeek ${each.key} secrets (populate version out-of-band via CLI/Console)"
  kms_key_id              = aws_kms_key.main.arn
  recovery_window_in_days = 0

  tags = {
    Name = "${var.project_name}/${var.environment}/${each.key}"
  }
}

# -----------------------------------------------------------------------------
# AWS SSM Parameter Store ($0.00 Standard Tier Runtime Configuration)
# Note: /voiceseek/prod/dialer-url is added in T6 (alb-asg.tf) after Internal ALB.
# -----------------------------------------------------------------------------
resource "aws_ssm_parameter" "app" {
  for_each = local.ssm_app_parameters

  name        = each.value.name
  description = each.value.description
  type        = "String"
  tier        = "Standard"
  value       = each.value.value

  tags = {
    Name = each.value.name
  }
}
