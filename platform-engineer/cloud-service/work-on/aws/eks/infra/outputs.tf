output "cluster_name" {
  description = "EKS cluster name."
  value       = aws_eks_cluster.this.name
}

output "cluster_endpoint" {
  description = "EKS Kubernetes API server endpoint."
  value       = aws_eks_cluster.this.endpoint
}

output "kubeconfig_cmd" {
  description = "Command to configure kubectl for this cluster."
  value       = "aws eks update-kubeconfig --region ${var.aws_region} --name ${aws_eks_cluster.this.name}"
}

output "vpc_id" {
  description = "VPC ID."
  value       = aws_vpc.this.id
}

output "public_subnet_ids" {
  description = "Public subnet IDs (ALB / NAT GW)."
  value       = { for k, s in aws_subnet.public : k => s.id }
}

output "private_app_subnet_ids" {
  description = "Private app subnet IDs (EKS nodes & Pods)."
  value       = { for k, s in aws_subnet.private_app : k => s.id }
}

output "data_subnet_ids" {
  description = "Isolated data subnet IDs (RDS / Valkey)."
  value       = { for k, s in aws_subnet.data : k => s.id }
}

output "kms_key_arn" {
  description = "Customer-managed KMS key ARN encrypting EKS/EBS/ECR/Data/S3/Secrets."
  value       = aws_kms_key.eks.arn
}

output "media_bucket_name" {
  description = "KMS-encrypted S3 media bucket name."
  value       = aws_s3_bucket.media.bucket
}

output "ecr_repository_urls" {
  description = "ECR repository URLs for frontend, backend, and dialer."
  value       = { for k, r in aws_ecr_repository.app : k => r.repository_url }
}

output "rds_endpoint" {
  description = "RDS PostgreSQL hostname."
  value       = aws_db_instance.postgres.address
}

output "valkey_primary_endpoint" {
  description = "ElastiCache Valkey primary TLS endpoint."
  value       = aws_elasticache_replication_group.valkey.primary_endpoint_address
}

output "jenkins_port_forward_cmd" {
  description = "Command to access Jenkins locally without exposing it publicly."
  value       = var.enable_jenkins ? "kubectl -n jenkins port-forward svc/jenkins 8080:8080" : "Jenkins disabled"
}

output "jenkins_admin_password_cmd" {
  description = "Command to retrieve Jenkins initial admin password securely (never printed by Terraform)."
  value       = var.enable_jenkins ? "kubectl exec -n jenkins svc/jenkins -c jenkins -- /bin/cat /run/secrets/additional/chart-admin-password && echo" : "Jenkins disabled"
}
