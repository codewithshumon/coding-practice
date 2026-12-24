# ──────────────────────── Core & Naming ────────────────────────
variable "aws_region" {
  description = "AWS region for the VoiceSeek EKS stack."
  type        = string
  default     = "us-east-2"
}

variable "project_name" {
  description = "Project prefix for resource naming and tags."
  type        = string
  default     = "voiceseek"
}

variable "environment" {
  description = "Deployment environment label (e.g., prod, staging)."
  type        = string
  default     = "prod"
}

variable "cluster_name" {
  description = "Amazon EKS cluster name."
  type        = string
  default     = "voiceseek-eks-prod"
}

variable "kubernetes_version" {
  description = "Amazon EKS Kubernetes minor version."
  type        = string
  default     = "1.37"
}

variable "admin_role_arn" {
  description = "Optional IAM role/user ARN granted EKS cluster-admin access (defaults to caller if empty)."
  type        = string
  default     = ""
}

# ──────────────────────── Networking ────────────────────────
variable "vpc_cidr" {
  description = "VPC CIDR block (3-tier x 3 AZ layout)."
  type        = string
  default     = "10.10.0.0/16"
}

variable "az_count" {
  description = "Number of Availability Zones to span (default 3)."
  type        = number
  default     = 3

  validation {
    condition     = var.az_count >= 2 && var.az_count <= 3
    error_message = "az_count must be 2 or 3."
  }
}

variable "enable_vpc_flow_logs" {
  description = "Enable VPC Flow Logs to CloudWatch (extra ingest cost when true)."
  type        = bool
  default     = false
}

# ──────────────────────── DNS & TLS (Reusable $0 Assets) ────────────────────────
variable "domain_name" {
  description = "Public hostname for VoiceSeek frontend/API."
  type        = string
  default     = "voiceseek.shumon.site"
}

variable "jenkins_domain_name" {
  description = "Optional public hostname for Jenkins webhooks (used when enable_jenkins_ingress = true)."
  type        = string
  default     = "jenkins.shumon.site"
}

variable "acm_certificate_arn" {
  description = "Existing ACM wildcard certificate ARN (*.shumon.site) in us-east-2."
  type        = string
}

# ──────────────────────── Compute & Karpenter (Free-Plan Safe!) ────────────────────────
variable "system_node_instance_types" {
  description = "EC2 instance types for the managed system node group (x86_64 Free-Plan safe)."
  type        = list(string)
  default     = ["c7i-flex.large"]
}

variable "system_node_desired" {
  description = "Desired count for system managed node group."
  type        = number
  default     = 2
}

variable "system_node_min" {
  description = "Minimum count for system managed node group."
  type        = number
  default     = 1
}

variable "system_node_max" {
  description = "Maximum count for system managed node group."
  type        = number
  default     = 3
}

variable "karpenter_version" {
  description = "Karpenter Helm chart OCI version."
  type        = string
  default     = "1.15.5"
}

variable "karpenter_instance_types" {
  description = "Allowed EC2 instance types in the Karpenter voiceseek-apps NodePool."
  type        = list(string)
  default     = ["c7i-flex.large", "m7i-flex.large"]
}

# ──────────────────────── Data Tier (RDS, Valkey, Secrets) ────────────────────────
variable "rds_engine_version" {
  description = "RDS PostgreSQL engine version."
  type        = string
  default     = "16.16"
}

variable "rds_instance_class" {
  description = "RDS instance class (db.t4g.micro is Free-Plan eligible)."
  type        = string
  default     = "db.t4g.micro"
}

variable "rds_allocated_storage" {
  description = "RDS gp3 storage size in GiB."
  type        = number
  default     = 20
}

variable "rds_db_name" {
  description = "Initial PostgreSQL database name."
  type        = string
  default     = "voiceseek"
}

variable "rds_username" {
  description = "RDS master username."
  type        = string
  default     = "voiceseek"
}

variable "rds_backup_retention_period" {
  description = "RDS automated backup retention in days (must be 0 on AWS Free Plan)."
  type        = number
  default     = 0
}

variable "db_password" {
  description = "Optional RDS password; leave empty to auto-generate a strong random password."
  type        = string
  default     = ""
  sensitive   = true
}

variable "valkey_engine_version" {
  description = "ElastiCache Valkey engine version."
  type        = string
  default     = "8.2"
}

variable "valkey_node_type" {
  description = "ElastiCache Valkey node type."
  type        = string
  default     = "cache.t4g.micro"
}

# ──────────────────────── Feature Toggles (Step 08–10 Optional Stacks!) ────────────────────────
variable "enable_jenkins" {
  description = "Install Jenkins Controller on EKS with KMS-encrypted gp3 PVC."
  type        = bool
  default     = true
}

variable "enable_jenkins_ingress" {
  description = "Expose Jenkins over HTTPS on the shared ALB (needed for instant GitHub webhooks)."
  type        = bool
  default     = false
}

variable "enable_keda" {
  description = "Step 08.2: Install KEDA event-driven autoscaler."
  type        = bool
  default     = false
}

variable "enable_argo_rollouts" {
  description = "Step 08.2: Install Argo Rollouts for canary / blue-green deployments."
  type        = bool
  default     = false
}

variable "enable_argocd" {
  description = "Step 09.4: Install ArgoCD for GitOps continuous delivery."
  type        = bool
  default     = false
}

variable "enable_kyverno" {
  description = "Step 10.1: Install Kyverno policy engine."
  type        = bool
  default     = false
}

variable "enable_observability" {
  description = "Step 10.2: Install Prometheus + Grafana + Loki monitoring stack."
  type        = bool
  default     = false
}
