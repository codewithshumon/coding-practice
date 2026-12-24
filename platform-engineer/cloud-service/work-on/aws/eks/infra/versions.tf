terraform {
  required_version = ">= 1.10.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.80"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.35"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.17"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
    http = {
      source  = "hashicorp/http"
      version = "~> 3.4"
    }
  }

  # Optional Remote State (uncomment after bootstrapping an S3 state bucket).
  # Terraform 1.10+ supports native S3 locking (use_lockfile = true) without DynamoDB.
  # backend "s3" {
  #   bucket       = "voiceseek-prod-tf-state-043699392309"
  #   key          = "eks/prod/terraform.tfstate"
  #   region       = "us-east-2"
  #   encrypt      = true
  #   use_lockfile = true
  # }
}
