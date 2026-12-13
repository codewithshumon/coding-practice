output "vpc_id" {
  description = "ID of the VoiceSeek 3-tier VPC"
  value       = aws_vpc.main.id
}

output "public_alb_dns_name" {
  description = "Public ALB DNS target — point your Namecheap CNAME for voiceseek.shumon.site here"
  value       = aws_lb.public.dns_name
}

output "internal_dialer_alb_dns_name" {
  description = "Internal Dialer ALB DNS stored in SSM /voiceseek/prod/dialer-url"
  value       = aws_lb.internal.dns_name
}

output "rds_endpoint" {
  description = "RDS PostgreSQL endpoint address:port"
  value       = aws_db_instance.postgres.endpoint
}

output "valkey_primary_endpoint" {
  description = "ElastiCache Valkey primary endpoint address"
  value       = aws_elasticache_replication_group.valkey.primary_endpoint_address
}

output "media_bucket_name" {
  description = "KMS-encrypted S3 bucket for recordings and leads"
  value       = aws_s3_bucket.kms["media"].bucket
}

output "deploy_artifacts_bucket_name" {
  description = "KMS-encrypted S3 bucket for CI/CD release bundles"
  value       = aws_s3_bucket.kms["deploy_artifacts"].bucket
}

output "codepipeline_name" {
  description = "AWS CodePipeline V2 pipeline name"
  value       = aws_codepipeline.main.name
}

output "asg_names" {
  description = "Auto Scaling Group names refreshed sequentially by CodeBuild deploy stage"
  value       = { for k, v in aws_autoscaling_group.tiers : k => v.name }
}

output "billing_sns_topic_arn" {
  description = "ARN of SNS billing alerts topic (confirm subscription email after apply)"
  value       = aws_sns_topic.billing_alerts.arn
}
