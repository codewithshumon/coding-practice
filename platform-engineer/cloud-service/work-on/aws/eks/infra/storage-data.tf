# ──────────────────────── S3 Media Bucket (KMS + Versioned + Private) ────────────────────────
resource "aws_s3_bucket" "media" {
  bucket        = local.media_bucket_name
  force_destroy = true

  tags = {
    Name = local.media_bucket_name
  }
}

resource "aws_s3_bucket_public_access_block" "media" {
  bucket = aws_s3_bucket.media.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "media" {
  bucket = aws_s3_bucket.media.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "media" {
  bucket = aws_s3_bucket.media.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = aws_kms_key.eks.arn
    }
    bucket_key_enabled = true
  }
}

# ──────────────────────── Data Security Group (Strict Cluster SG Only) ────────────────────────
resource "aws_security_group" "db" {
  name        = "${var.project_name}-eks-db-sg"
  description = "Allows PostgreSQL (5432) and Valkey TLS (6379) strictly from EKS cluster SG"
  vpc_id      = aws_vpc.this.id

  ingress {
    description     = "PostgreSQL from EKS nodes/pods"
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_eks_cluster.this.vpc_config[0].cluster_security_group_id]
  }

  ingress {
    description     = "Valkey TLS from EKS nodes/pods"
    from_port       = 6379
    to_port         = 6379
    protocol        = "tcp"
    security_groups = [aws_eks_cluster.this.vpc_config[0].cluster_security_group_id]
  }

  egress {
    description = "Outbound VPC/default"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = [var.vpc_cidr]
  }

  tags = {
    Name = "${var.project_name}-eks-db-sg"
  }
}

# ──────────────────────── Isolated Data Subnet Groups ────────────────────────
resource "aws_db_subnet_group" "postgres" {
  name       = "${var.project_name}-eks-db-subnet-group"
  subnet_ids = [for s in aws_subnet.data : s.id]

  tags = {
    Name = "${var.project_name}-eks-db-subnet-group"
  }
}

resource "aws_elasticache_subnet_group" "valkey" {
  name       = "${var.project_name}-eks-cache-subnet-group"
  subnet_ids = [for s in aws_subnet.data : s.id]

  tags = {
    Name = "${var.project_name}-eks-cache-subnet-group"
  }
}

# ──────────────────────── RDS PostgreSQL 16 (Free-Plan Safe!) ────────────────────────
resource "random_password" "db" {
  length  = 28
  special = false # Avoids URL-encoding issues inside postgresql:// DATABASE_URL
}

locals {
  effective_db_password = var.db_password != "" ? var.db_password : random_password.db.result
}

resource "aws_db_instance" "postgres" {
  identifier     = "${var.project_name}-eks-db"
  engine         = "postgres"
  engine_version = var.rds_engine_version
  instance_class = var.rds_instance_class

  allocated_storage = var.rds_allocated_storage
  storage_type      = "gp3"
  storage_encrypted = true
  kms_key_id        = aws_kms_key.eks.arn

  db_name  = var.rds_db_name
  username = var.rds_username
  password = local.effective_db_password

  db_subnet_group_name   = aws_db_subnet_group.postgres.name
  vpc_security_group_ids = [aws_security_group.db.id]
  publicly_accessible    = false

  # Free-Plan safe defaults (backup_retention_period = 0, Performance Insights OFF)
  backup_retention_period      = var.rds_backup_retention_period
  performance_insights_enabled = false
  skip_final_snapshot          = true
  deletion_protection          = false
  auto_minor_version_upgrade   = true

  tags = {
    Name = "${var.project_name}-eks-db"
  }
}

# ──────────────────────── ElastiCache Valkey 8.2 (TLS Required!) ────────────────────────
resource "aws_elasticache_replication_group" "valkey" {
  replication_group_id = "${var.project_name}-eks-redis"
  description          = "VoiceSeek EKS Valkey (Redis-compatible) cache with TLS"

  engine             = "valkey"
  engine_version     = var.valkey_engine_version
  node_type          = var.valkey_node_type
  port               = 6379
  num_cache_clusters = 1 # Cluster Mode Disabled, 0 replicas (Free-Plan friendly)

  subnet_group_name  = aws_elasticache_subnet_group.valkey.name
  security_group_ids = [aws_security_group.db.id]

  transit_encryption_enabled = true
  at_rest_encryption_enabled = true
  kms_key_id                 = aws_kms_key.eks.arn
  snapshot_retention_limit   = 0

  tags = {
    Name = "${var.project_name}-eks-redis"
  }
}

# ──────────────────────── 4 KMS-Encrypted Secrets Manager Secrets ────────────────────────
resource "random_id" "jwt_access" {
  byte_length = 32
}

resource "random_id" "jwt_refresh" {
  byte_length = 32
}

resource "aws_secretsmanager_secret" "db" {
  name                    = "${var.project_name}/eks/db"
  kms_key_id              = aws_kms_key.eks.arn
  recovery_window_in_days = 0
}

resource "aws_secretsmanager_secret_version" "db" {
  secret_id = aws_secretsmanager_secret.db.id
  secret_string = jsonencode({
    DATABASE_URL = "postgresql://${var.rds_username}:${local.effective_db_password}@${aws_db_instance.postgres.address}:5432/${var.rds_db_name}?sslmode=require"
  })
}

resource "aws_secretsmanager_secret" "redis" {
  name                    = "${var.project_name}/eks/redis"
  kms_key_id              = aws_kms_key.eks.arn
  recovery_window_in_days = 0
}

resource "aws_secretsmanager_secret_version" "redis" {
  secret_id = aws_secretsmanager_secret.redis.id
  secret_string = jsonencode({
    REDIS_URL = "rediss://${aws_elasticache_replication_group.valkey.primary_endpoint_address}:6379"
  })
}

resource "aws_secretsmanager_secret" "jwt" {
  name                    = "${var.project_name}/eks/jwt"
  kms_key_id              = aws_kms_key.eks.arn
  recovery_window_in_days = 0
}

resource "aws_secretsmanager_secret_version" "jwt" {
  secret_id = aws_secretsmanager_secret.jwt.id
  secret_string = jsonencode({
    JWT_ACCESS_SECRET  = random_id.jwt_access.hex
    JWT_REFRESH_SECRET = random_id.jwt_refresh.hex
  })
}

resource "aws_secretsmanager_secret" "telephony" {
  name                    = "${var.project_name}/eks/telephony"
  kms_key_id              = aws_kms_key.eks.arn
  recovery_window_in_days = 0
}

resource "aws_secretsmanager_secret_version" "telephony" {
  secret_id = aws_secretsmanager_secret.telephony.id
  secret_string = jsonencode({
    TELEPHONY_PROVIDER    = "twilio"
    TWILIO_ACCOUNT_SID    = "ACxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
    TWILIO_AUTH_TOKEN     = "placeholder"
    TWILIO_PHONE_NUMBER   = "+15550000000"
    OPENAI_API_KEY        = "sk-test-placeholder"
    STRIPE_SECRET_KEY     = "sk_test_placeholder"
    STRIPE_WEBHOOK_SECRET = "whsec_placeholder"
  })

  # Real Twilio/OpenAI/Stripe keys updated in AWS won't be overwritten on future applies.
  lifecycle {
    ignore_changes = [secret_string]
  }
}
