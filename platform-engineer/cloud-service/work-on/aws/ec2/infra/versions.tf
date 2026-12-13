terraform {
  required_version = ">= 1.9.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.80"
    }
  }

  # Production Remote State (uncomment after bootstrapping the state S3 bucket):
  # Note: Terraform 1.10+ supports native S3 lockfiles (use_lockfile = true) without DynamoDB.
  # backend "s3" {
  #   bucket       = "voiceseek-prod-tf-state-043699392309"
  #   key          = "ec2/prod/terraform.tfstate"
  #   region       = "us-east-2"
  #   encrypt      = true
  #   use_lockfile = true
  # }
}
