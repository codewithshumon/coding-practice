locals {
  codebuild_jobs = {
    build = {
      description = "Compile Go Dialer, NestJS Backend, and Next.js Frontend natively on ARM64 and upload bundles to S3"
      buildspec   = "buildspec.yml"
      env_vars = {
        ARTIFACT_BUCKET = aws_s3_bucket.kms["deploy_artifacts"].bucket
      }
    }
    deploy = {
      description = "Trigger zero-downtime rolling Instance Refresh across Dialer, Backend, and Frontend ASGs"
      buildspec   = "deploy/ec2/buildspec-deploy.yml"
      env_vars    = {}
    }
  }

  budget_notifications = [
    { threshold = 50, type = "ACTUAL" },
    { threshold = 80, type = "ACTUAL" },
    { threshold = 100, type = "FORECASTED" },
  ]
}

# -----------------------------------------------------------------------------
# CodeBuild IAM Role & 2 ARM64 CodeBuild Projects (build + deploy)
# -----------------------------------------------------------------------------
data "aws_iam_policy_document" "codebuild_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["codebuild.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "codebuild" {
  name               = "${var.project_name}-codebuild-role"
  assume_role_policy = data.aws_iam_policy_document.codebuild_assume_role.json

  tags = {
    Name = "${var.project_name}-codebuild-role"
    Tier = "cicd"
  }
}

data "aws_iam_policy_document" "codebuild" {
  statement {
    sid       = "WriteCodeBuildLogs"
    effect    = "Allow"
    actions   = ["logs:CreateLogGroup", "logs:CreateLogStream", "logs:PutLogEvents"]
    resources = ["arn:aws:logs:${var.aws_region}:${local.account_id}:log-group:/aws/codebuild/${var.project_name}-*"]
  }

  statement {
    sid     = "ReadWriteDeployArtifacts"
    effect  = "Allow"
    actions = ["s3:GetObject", "s3:GetObjectVersion", "s3:PutObject"]
    resources = [
      aws_s3_bucket.kms["deploy_artifacts"].arn,
      "${aws_s3_bucket.kms["deploy_artifacts"].arn}/*",
    ]
  }

  statement {
    sid       = "ListDeployArtifactsBucket"
    effect    = "Allow"
    actions   = ["s3:ListBucket", "s3:GetBucketLocation"]
    resources = [aws_s3_bucket.kms["deploy_artifacts"].arn]
  }

  statement {
    sid    = "UseCMKForDeployArtifacts"
    effect = "Allow"
    actions = [
      "kms:Decrypt",
      "kms:Encrypt",
      "kms:ReEncrypt*",
      "kms:GenerateDataKey*",
      "kms:DescribeKey",
    ]
    resources = [aws_kms_key.main.arn]
  }

  statement {
    sid       = "StartASGInstanceRefresh"
    effect    = "Allow"
    actions   = ["autoscaling:StartInstanceRefresh"]
    resources = [for asg in aws_autoscaling_group.tiers : asg.arn]
  }

  statement {
    sid       = "DescribeASGInstanceRefreshes"
    effect    = "Allow"
    actions   = ["autoscaling:DescribeInstanceRefreshes", "autoscaling:DescribeAutoScalingGroups"]
    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "codebuild" {
  name   = "${var.project_name}-codebuild-policy"
  role   = aws_iam_role.codebuild.id
  policy = data.aws_iam_policy_document.codebuild.json
}

resource "aws_codebuild_project" "pipeline" {
  for_each = local.codebuild_jobs

  name          = "${var.project_name}-${var.environment}-${each.key}"
  description   = each.value.description
  service_role  = aws_iam_role.codebuild.arn
  build_timeout = 30

  artifacts {
    type = "CODEPIPELINE"
  }

  environment {
    compute_type                = "BUILD_GENERAL1_SMALL"
    image                       = "aws/codebuild/amazonlinux-aarch64-standard:3.0"
    type                        = "ARM_CONTAINER"
    image_pull_credentials_type = "CODEBUILD"

    dynamic "environment_variable" {
      for_each = each.value.env_vars
      content {
        name  = environment_variable.key
        value = environment_variable.value
      }
    }
  }

  source {
    type      = "CODEPIPELINE"
    buildspec = each.value.buildspec
  }

  logs_config {
    cloudwatch_logs {
      group_name = "/aws/codebuild/${var.project_name}-${var.environment}-${each.key}"
    }
  }

  tags = {
    Name = "${var.project_name}-${var.environment}-${each.key}"
    Tier = "cicd"
  }
}

# -----------------------------------------------------------------------------
# CodePipeline V2 (Source: GitHub CodeConnections -> Build -> Deploy ASG Refresh)
# -----------------------------------------------------------------------------
data "aws_iam_policy_document" "codepipeline_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["codepipeline.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "codepipeline" {
  name               = "${var.project_name}-codepipeline-role"
  assume_role_policy = data.aws_iam_policy_document.codepipeline_assume_role.json

  tags = {
    Name = "${var.project_name}-codepipeline-role"
    Tier = "cicd"
  }
}

data "aws_iam_policy_document" "codepipeline" {
  statement {
    sid       = "UseGitHubConnection"
    effect    = "Allow"
    actions   = ["codestar-connections:UseConnection", "codeconnections:UseConnection"]
    resources = [var.github_connection_arn]
  }

  statement {
    sid       = "ArtifactStoreS3"
    effect    = "Allow"
    actions   = ["s3:GetObject", "s3:GetObjectVersion", "s3:GetBucketVersioning", "s3:PutObject", "s3:PutObjectAcl"]
    resources = [aws_s3_bucket.kms["deploy_artifacts"].arn, "${aws_s3_bucket.kms["deploy_artifacts"].arn}/*"]
  }

  statement {
    sid       = "ArtifactStoreKMS"
    effect    = "Allow"
    actions   = ["kms:Decrypt", "kms:Encrypt", "kms:GenerateDataKey*", "kms:DescribeKey"]
    resources = [aws_kms_key.main.arn]
  }

  statement {
    sid       = "RunCodeBuildProjects"
    effect    = "Allow"
    actions   = ["codebuild:BatchGetBuilds", "codebuild:StartBuild"]
    resources = [for p in aws_codebuild_project.pipeline : p.arn]
  }
}

resource "aws_iam_role_policy" "codepipeline" {
  name   = "${var.project_name}-codepipeline-policy"
  role   = aws_iam_role.codepipeline.id
  policy = data.aws_iam_policy_document.codepipeline.json
}

resource "aws_codepipeline" "main" {
  name           = "${var.project_name}-${var.environment}-pipeline"
  role_arn       = aws_iam_role.codepipeline.arn
  pipeline_type  = "V2"
  execution_mode = "QUEUED"

  artifact_store {
    location = aws_s3_bucket.kms["deploy_artifacts"].bucket
    type     = "S3"

    encryption_key {
      id   = aws_kms_key.main.arn
      type = "KMS"
    }
  }

  stage {
    name = "Source"

    action {
      name             = "GitHubSource"
      category         = "Source"
      owner            = "AWS"
      provider         = "CodeStarSourceConnection"
      version          = "1"
      output_artifacts = ["source_output"]

      configuration = {
        ConnectionArn        = var.github_connection_arn
        FullRepositoryId     = var.github_repo
        BranchName           = "main"
        OutputArtifactFormat = "CODE_ZIP"
      }
    }
  }

  stage {
    name = "Build"

    action {
      name             = "BuildARM64Apps"
      category         = "Build"
      owner            = "AWS"
      provider         = "CodeBuild"
      input_artifacts  = ["source_output"]
      output_artifacts = ["build_output"]
      version          = "1"

      configuration = {
        ProjectName = aws_codebuild_project.pipeline["build"].name
      }
    }
  }

  stage {
    name = "Deploy"

    action {
      name            = "ZeroDowntimeASGRefresh"
      category        = "Build"
      owner           = "AWS"
      provider        = "CodeBuild"
      input_artifacts = ["source_output"]
      version         = "1"

      configuration = {
        ProjectName = aws_codebuild_project.pipeline["deploy"].name
      }
    }
  }

  tags = {
    Name = "${var.project_name}-${var.environment}-pipeline"
    Tier = "cicd"
  }
}

# -----------------------------------------------------------------------------
# FinOps Guardrails: SNS Billing Alerts + AWS Monthly Cost Budget ($0.00)
# -----------------------------------------------------------------------------
resource "aws_sns_topic" "billing_alerts" {
  name = "${var.project_name}-billing-alerts"

  tags = {
    Name = "${var.project_name}-billing-alerts"
    Tier = "finops"
  }
}

data "aws_iam_policy_document" "billing_sns" {
  statement {
    sid       = "AllowAWSBudgetsToPublish"
    effect    = "Allow"
    actions   = ["SNS:Publish"]
    resources = [aws_sns_topic.billing_alerts.arn]

    principals {
      type        = "Service"
      identifiers = ["budgets.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [local.account_id]
    }

    condition {
      test     = "ArnLike"
      variable = "aws:SourceArn"
      values   = ["arn:aws:budgets::${local.account_id}:*"]
    }
  }
}

resource "aws_sns_topic_policy" "billing_alerts" {
  arn    = aws_sns_topic.billing_alerts.arn
  policy = data.aws_iam_policy_document.billing_sns.json
}

resource "aws_sns_topic_subscription" "billing_email" {
  topic_arn = aws_sns_topic.billing_alerts.arn
  protocol  = "email"
  endpoint  = var.alert_email
}

resource "aws_budgets_budget" "monthly" {
  name         = "${var.project_name}-monthly-budget"
  budget_type  = "COST"
  limit_amount = var.monthly_budget_limit_usd
  limit_unit   = "USD"
  time_unit    = "MONTHLY"

  dynamic "notification" {
    for_each = local.budget_notifications
    content {
      comparison_operator        = "GREATER_THAN"
      threshold                  = notification.value.threshold
      threshold_type             = "PERCENTAGE"
      notification_type          = notification.value.type
      subscriber_email_addresses = [var.alert_email]
      subscriber_sns_topic_arns  = [aws_sns_topic.billing_alerts.arn]
    }
  }

  depends_on = [aws_sns_topic_policy.billing_alerts]
}
