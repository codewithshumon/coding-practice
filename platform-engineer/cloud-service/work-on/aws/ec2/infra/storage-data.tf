locals {
  kms_buckets = {
    media = {
      name                      = "${var.project_name}-${var.environment}-media-${local.account_id}"
      purpose                   = "call-recordings-and-leads"
      tier                      = "data"
      newer_noncurrent_versions = null
    }
    deploy_artifacts = {
      name                      = "${var.project_name}-${var.environment}-deploy-artifacts-${local.account_id}"
      purpose                   = "cicd-deploy-bundles"
      tier                      = "cicd"
      newer_noncurrent_versions = 5
    }
  }
}

# -----------------------------------------------------------------------------
# 2 KMS-Encrypted Application S3 Buckets (Media & Deploy Artifacts)
# -----------------------------------------------------------------------------
resource "aws_s3_bucket" "kms" {
  for_each = local.kms_buckets

  bucket = each.value.name

  tags = {
    Name    = each.value.name
    Purpose = each.value.purpose
    Tier    = each.value.tier
  }
}

resource "aws_s3_bucket_public_access_block" "kms" {
  for_each = local.kms_buckets

  bucket                  = aws_s3_bucket.kms[each.key].id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "kms" {
  for_each = local.kms_buckets

  bucket = aws_s3_bucket.kms[each.key].id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "kms" {
  for_each = local.kms_buckets

  bucket = aws_s3_bucket.kms[each.key].id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = aws_kms_key.main.arn
    }
    bucket_key_enabled = true
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "kms" {
  for_each = local.kms_buckets

  bucket = aws_s3_bucket.kms[each.key].id

  rule {
    id     = "expire-noncurrent-and-aborted-uploads"
    status = "Enabled"

    filter {}

    noncurrent_version_expiration {
      noncurrent_days           = 30
      newer_noncurrent_versions = each.value.newer_noncurrent_versions
    }

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }

  rule {
    id     = "clean-expired-delete-markers"
    status = "Enabled"

    filter {}

    expiration {
      expired_object_delete_marker = true
    }
  }

  depends_on = [aws_s3_bucket_versioning.kms]
}

# Send Media Server Access Logs to the separate SSE-S3 logs bucket (no loop)
resource "aws_s3_bucket_logging" "media" {
  bucket        = aws_s3_bucket.kms["media"].id
  target_bucket = aws_s3_bucket.vpc_flow_logs.id
  target_prefix = "s3-access-logs/media/"
}

# -----------------------------------------------------------------------------
# RDS PostgreSQL 16 (Isolated Data Subnets, CMK Encrypted, IAM Auth + Insights)
# -----------------------------------------------------------------------------
resource "aws_db_subnet_group" "main" {
  name        = "${var.project_name}-${var.environment}-db-subnet-group"
  description = "Isolated Multi-AZ Data Subnets (2a, 2b, 2c) for VoiceSeek RDS PostgreSQL"
  subnet_ids  = [for s in aws_subnet.data : s.id]

  tags = {
    Name = "${var.project_name}-${var.environment}-db-subnet-group"
    Tier = "isolated-data"
  }
}

resource "aws_db_instance" "postgres" {
  identifier = "${var.project_name}-${var.environment}-db"

  engine         = "postgres"
  engine_version = "16"
  # Lab/Free-Tier: db.t4g.micro + multi_az = false.
  # Paid Production: db.t4g.small + multi_az = true + deletion_protection = true.
  instance_class = "db.t4g.micro"
  multi_az       = false

  allocated_storage     = 20
  max_allocated_storage = 1000
  storage_type          = "gp3"
  storage_encrypted     = true
  kms_key_id            = aws_kms_key.main.arn

  db_name  = "voiceseek"
  username = "voiceseek_admin"
  password = var.db_password

  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [aws_security_group.tiers["db"].id]
  publicly_accessible    = false

  iam_database_authentication_enabled = true
  # AWS Free Plan caps backup_retention_period at 0 and db.t4g.micro does not support Performance Insights.
  # Paid Production (db.t4g.small+): set backup_retention_period = 7, performance_insights_enabled = true,
  # performance_insights_kms_key_id = aws_kms_key.main.arn, performance_insights_retention_period = 7.
  backup_retention_period         = 0
  enabled_cloudwatch_logs_exports = ["postgresql", "upgrade"]
  performance_insights_enabled    = false

  # Set deletion_protection = true and skip_final_snapshot = false in live prod
  deletion_protection = false
  skip_final_snapshot = true

  tags = {
    Name = "${var.project_name}-${var.environment}-db"
    Tier = "isolated-data"
  }
}

# Store RDS endpoint + credentials in voiceseek/prod/db for fetch-secrets.sh
resource "aws_secretsmanager_secret" "db" {
  name                    = "${var.project_name}/${var.environment}/db"
  description             = "RDS PostgreSQL endpoint and credentials for VoiceSeek Backend & Dialer"
  kms_key_id              = aws_kms_key.main.arn
  recovery_window_in_days = 0

  tags = {
    Name = "${var.project_name}/${var.environment}/db"
    Tier = "isolated-data"
  }
}

resource "aws_secretsmanager_secret_version" "db" {
  secret_id = aws_secretsmanager_secret.db.id
  secret_string = jsonencode({
    username = aws_db_instance.postgres.username
    password = var.db_password
    engine   = "postgres"
    host     = aws_db_instance.postgres.address
    port     = aws_db_instance.postgres.port
    dbname   = aws_db_instance.postgres.db_name
  })
}

# -----------------------------------------------------------------------------
# Amazon ElastiCache Valkey (Cluster Mode Disabled for BullMQ Lua Scripts)
# -----------------------------------------------------------------------------
resource "aws_elasticache_subnet_group" "main" {
  name        = "${var.project_name}-${var.environment}-cache-subnet-group"
  description = "Isolated Data Subnets (2a, 2b, 2c) for VoiceSeek ElastiCache Valkey"
  subnet_ids  = [for s in aws_subnet.data : s.id]

  tags = {
    Name = "${var.project_name}-${var.environment}-cache-subnet-group"
    Tier = "isolated-data"
  }
}

resource "aws_elasticache_replication_group" "valkey" {
  replication_group_id = "${var.project_name}-${var.environment}-redis"
  description          = "VoiceSeek Valkey cache (Cluster Mode Disabled for BullMQ, Dialer locks & Socket.IO)"

  engine               = "valkey"
  engine_version       = "8.0"
  parameter_group_name = "default.valkey8"
  node_type            = "cache.t4g.micro"
  # Lab/Free-Tier: 1 node. Paid Production: num_cache_clusters = 2 + automatic_failover_enabled = true + multi_az_enabled = true.
  num_cache_clusters = 1
  port               = 6379

  subnet_group_name  = aws_elasticache_subnet_group.main.name
  security_group_ids = [aws_security_group.tiers["db"].id]

  at_rest_encryption_enabled = true
  kms_key_id                 = aws_kms_key.main.arn
  transit_encryption_enabled = true

  tags = {
    Name = "${var.project_name}-${var.environment}-redis"
    Tier = "isolated-data"
  }
}

resource "aws_ssm_parameter" "redis_url" {
  name        = "/${var.project_name}/${var.environment}/redis-url"
  description = "ElastiCache Valkey TLS endpoint read by Backend and Dialer via fetch-secrets.sh"
  type        = "String"
  tier        = "Standard"
  value       = "rediss://${aws_elasticache_replication_group.valkey.primary_endpoint_address}:6379"

  tags = {
    Name = "/${var.project_name}/${var.environment}/redis-url"
    Tier = "isolated-data"
  }
}
