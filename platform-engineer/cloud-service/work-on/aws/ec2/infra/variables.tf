variable "aws_region" {
  description = "Primary AWS region for VoiceSeek production infrastructure"
  type        = string
  default     = "us-east-2"
}

variable "project_name" {
  description = "Project prefix for resource names and FinOps tags"
  type        = string
  default     = "voiceseek"
}

variable "environment" {
  description = "Deployment environment name (e.g., prod, staging)"
  type        = string
  default     = "prod"
}

variable "vpc_cidr" {
  description = "CIDR block for the 3-tier VoiceSeek VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "domain_name" {
  description = "Public domain served by voiceseek-prod-alb"
  type        = string
  default     = "voiceseek.shumon.site"
}

variable "acm_certificate_arn" {
  description = "ARN of existing Issued wildcard ACM certificate in us-east-2"
  type        = string
}

variable "golden_ami_id" {
  description = "Packer-built Golden AMI ID (Ubuntu 24.04 ARM64, Node 22, Nginx, CW Agent)"
  type        = string
}

variable "github_repo" {
  description = "GitHub repository in owner/repo format for CodePipeline Source"
  type        = string
  default     = "acoscale/voiceseek"
}

variable "github_connection_arn" {
  description = "ARN of AWS CodeConnections GitHub App connection"
  type        = string
}

variable "db_password" {
  description = "Master password for RDS PostgreSQL (pass via TF_VAR_db_password, never commit)"
  type        = string
  sensitive   = true
}

variable "alert_email" {
  description = "Email endpoint for SNS billing alerts and AWS Budget thresholds"
  type        = string
}

variable "monthly_budget_limit_usd" {
  description = "Monthly AWS cost budget cap in USD"
  type        = string
  default     = "10.00"
}
