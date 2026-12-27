locals {
  account_id = data.aws_caller_identity.current.account_id

  pod_identity_trust_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "pods.eks.amazonaws.com" }
      Action    = ["sts:AssumeRole", "sts:TagSession"]
    }]
  })

  ec2_trust_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })

  node_managed_policies = toset([
    "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy",
    "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy",
    "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly",
    "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore",
  ])

  ecr_repos = toset([
    "${var.project_name}/frontend",
    "${var.project_name}/backend",
    "${var.project_name}/dialer",
  ])

  media_bucket_name = "${var.project_name}-eks-media-${local.account_id}"
}

# ──────────────────────── KMS CMK (Single Key for EKS/EBS/ECR/Data/S3/Secrets) ────────────────────────
resource "aws_kms_key" "eks" {
  description             = "VoiceSeek EKS encryption key (secrets, EBS gp3, ECR, RDS, Valkey, S3, Secrets Manager)"
  deletion_window_in_days = 7
  enable_key_rotation     = true

  # Grant account root full key access so IAM policies (including EBS CSI KMS grants) evaluate cleanly.
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "EnableAccountIAMPolicies"
      Effect    = "Allow"
      Principal = { AWS = "arn:aws:iam::${local.account_id}:root" }
      Action    = "kms:*"
      Resource  = "*"
    }]
  })

  tags = {
    Name = "${var.project_name}-eks-kms"
  }
}

resource "aws_kms_alias" "eks" {
  name          = "alias/${var.project_name}-eks-kms"
  target_key_id = aws_kms_key.eks.key_id
}

# ──────────────────────── EKS Cluster & Managed Node IAM Roles ────────────────────────
resource "aws_iam_role" "cluster" {
  name = "${var.project_name}-eks-cluster-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "eks.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "cluster_policy" {
  role       = aws_iam_role.cluster.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
}

resource "aws_iam_role_policy_attachment" "cluster_vpc_controller" {
  role       = aws_iam_role.cluster.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSVPCResourceController"
}

resource "aws_iam_role" "node" {
  name               = "${var.project_name}-eks-node-role"
  assume_role_policy = local.ec2_trust_policy
}

resource "aws_iam_role_policy_attachment" "node_policies" {
  for_each = local.node_managed_policies

  role       = aws_iam_role.node.name
  policy_arn = each.value
}

# ──────────────────────── Karpenter Node IAM Role ────────────────────────
resource "aws_iam_role" "karpenter_node" {
  name               = "KarpenterNodeRole-${var.cluster_name}"
  assume_role_policy = local.ec2_trust_policy
}

resource "aws_iam_role_policy_attachment" "karpenter_node_policies" {
  for_each = local.node_managed_policies

  role       = aws_iam_role.karpenter_node.name
  policy_arn = each.value
}

# ──────────────────────── 1. Pod Identity: EBS CSI Driver (+ KMS Fix!) ────────────────────────
resource "aws_iam_role" "ebs_csi" {
  name               = "${var.project_name}-ebs-csi-pod-role"
  assume_role_policy = local.pod_identity_trust_policy
}

resource "aws_iam_role_policy_attachment" "ebs_csi_managed" {
  role       = aws_iam_role.ebs_csi.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonEBSCSIDriverPolicy"
}

# Phase 1 fix baked in Day 1: AmazonEBSCSIDriverPolicy does NOT grant CMK permissions.
resource "aws_iam_role_policy" "ebs_csi_kms" {
  name = "VoiceSeekEBSCsiKMSPolicy"
  role = aws_iam_role.ebs_csi.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["kms:CreateGrant", "kms:ListGrants", "kms:RevokeGrant"]
        Resource = aws_kms_key.eks.arn
        Condition = {
          Bool = { "kms:GrantIsForAWSResource" = "true" }
        }
      },
      {
        Effect = "Allow"
        Action = [
          "kms:Encrypt",
          "kms:Decrypt",
          "kms:ReEncrypt*",
          "kms:GenerateDataKey*",
          "kms:DescribeKey"
        ]
        Resource = aws_kms_key.eks.arn
      }
    ]
  })
}

# ──────────────────────── 2. Pod Identity: Karpenter Controller ────────────────────────
resource "aws_iam_role" "karpenter_controller" {
  name               = "KarpenterControllerRole-${var.cluster_name}"
  assume_role_policy = local.pod_identity_trust_policy
}

resource "aws_iam_role_policy" "karpenter_controller" {
  name = "KarpenterControllerPolicy"
  role = aws_iam_role.karpenter_controller.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "KarpenterEC2AndDiscovery"
        Effect = "Allow"
        Action = [
          "ssm:GetParameter",
          "ec2:DescribeImages",
          "ec2:RunInstances",
          "ec2:DescribeSubnets",
          "ec2:DescribeSecurityGroups",
          "ec2:DescribeLaunchTemplates",
          "ec2:DescribeInstances",
          "ec2:DescribeInstanceTypes",
          "ec2:DescribeInstanceTypeOfferings",
          "ec2:DeleteLaunchTemplate",
          "ec2:CreateTags",
          "ec2:CreateLaunchTemplate",
          "ec2:CreateFleet",
          "ec2:DescribeSpotPriceHistory",
          "ec2:DescribeAvailabilityZones",
          "ec2:TerminateInstances",
          "pricing:GetProducts"
        ]
        Resource = "*"
      },
      {
        Sid      = "PassKarpenterNodeRole"
        Effect   = "Allow"
        Action   = "iam:PassRole"
        Resource = aws_iam_role.karpenter_node.arn
      },
      {
        Sid      = "EKSClusterEndpointLookup"
        Effect   = "Allow"
        Action   = "eks:DescribeCluster"
        Resource = "arn:aws:eks:${var.aws_region}:${local.account_id}:cluster/${var.cluster_name}"
      },
      {
        Sid    = "AllowScopedInstanceProfileCreation"
        Effect = "Allow"
        Action = [
          "iam:CreateInstanceProfile",
          "iam:TagInstanceProfile",
          "iam:AddRoleToInstanceProfile",
          "iam:RemoveRoleFromInstanceProfile",
          "iam:DeleteInstanceProfile",
          "iam:GetInstanceProfile",
          "iam:ListInstanceProfiles"
        ]
        Resource = "*"
      }
    ]
  })
}

# ──────────────────────── 3. Pod Identity: Backend (S3 RW + Delete + KMS) ────────────────────────
resource "aws_iam_role" "backend_pod" {
  name               = "${var.project_name}-backend-pod-role"
  assume_role_policy = local.pod_identity_trust_policy
}

resource "aws_iam_role_policy" "backend_media" {
  name = "VoiceSeekBackendMediaPolicy"
  role = aws_iam_role.backend_pod.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["s3:ListBucket"]
        Resource = "arn:aws:s3:::${local.media_bucket_name}"
      },
      {
        Effect   = "Allow"
        Action   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
        Resource = "arn:aws:s3:::${local.media_bucket_name}/*"
      },
      {
        Effect = "Allow"
        Action = [
          "kms:Encrypt",
          "kms:Decrypt",
          "kms:GenerateDataKey*",
          "kms:DescribeKey"
        ]
        Resource = aws_kms_key.eks.arn
      }
    ]
  })
}

# ──────────────────────── 4. Pod Identity: Dialer (S3 RW, NO DeleteObject!) ────────────────────────
resource "aws_iam_role" "dialer_pod" {
  name               = "${var.project_name}-dialer-pod-role"
  assume_role_policy = local.pod_identity_trust_policy
}

resource "aws_iam_role_policy" "dialer_media" {
  name = "VoiceSeekDialerMediaPolicy"
  role = aws_iam_role.dialer_pod.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["s3:ListBucket"]
        Resource = "arn:aws:s3:::${local.media_bucket_name}"
      },
      {
        Effect   = "Allow"
        Action   = ["s3:GetObject", "s3:PutObject"]
        Resource = "arn:aws:s3:::${local.media_bucket_name}/*"
      },
      {
        Effect = "Allow"
        Action = [
          "kms:Encrypt",
          "kms:Decrypt",
          "kms:GenerateDataKey*",
          "kms:DescribeKey"
        ]
        Resource = aws_kms_key.eks.arn
      }
    ]
  })
}

# ──────────────────────── 5. Pod Identity: External Secrets Operator ────────────────────────
resource "aws_iam_role" "eso_pod" {
  name               = "${var.project_name}-eso-pod-role"
  assume_role_policy = local.pod_identity_trust_policy
}

resource "aws_iam_role_policy" "eso_secrets" {
  name = "VoiceSeekESOSecretsPolicy"
  role = aws_iam_role.eso_pod.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["secretsmanager:GetSecretValue", "secretsmanager:DescribeSecret"]
        Resource = "arn:aws:secretsmanager:${var.aws_region}:${local.account_id}:secret:${var.project_name}/eks/*"
      },
      {
        Effect   = "Allow"
        Action   = ["kms:Decrypt", "kms:DescribeKey"]
        Resource = aws_kms_key.eks.arn
      }
    ]
  })
}

# ──────────────────────── 6. Pod Identity: AWS Load Balancer Controller ────────────────────────
data "http" "lbc_iam_policy" {
  url = "https://raw.githubusercontent.com/kubernetes-sigs/aws-load-balancer-controller/main/docs/install/iam_policy.json"
}

resource "aws_iam_policy" "lbc" {
  name   = "AWSLoadBalancerControllerIAMPolicy"
  policy = data.http.lbc_iam_policy.response_body
}

resource "aws_iam_role" "lbc_pod" {
  name               = "${var.project_name}-lbc-pod-role"
  assume_role_policy = local.pod_identity_trust_policy
}

resource "aws_iam_role_policy_attachment" "lbc" {
  role       = aws_iam_role.lbc_pod.name
  policy_arn = aws_iam_policy.lbc.arn
}

# ──────────────────────── 7. Pod Identity: Jenkins BuildKit Agent (ECR Push Only) ────────────────────────
resource "aws_iam_role" "jenkins_agent" {
  name               = "${var.project_name}-jenkins-agent-role"
  assume_role_policy = local.pod_identity_trust_policy
}

resource "aws_iam_role_policy" "jenkins_ecr_push" {
  name = "VoiceSeekJenkinsECRPushPolicy"
  role = aws_iam_role.jenkins_agent.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["ecr:GetAuthorizationToken"]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "ecr:BatchCheckLayerAvailability",
          "ecr:GetDownloadUrlForLayer",
          "ecr:BatchGetImage",
          "ecr:PutImage",
          "ecr:InitiateLayerUpload",
          "ecr:UploadLayerPart",
          "ecr:CompleteLayerUpload"
        ]
        Resource = "arn:aws:ecr:${var.aws_region}:${local.account_id}:repository/${var.project_name}/*"
      },
      {
        Effect = "Allow"
        Action = [
          "kms:Encrypt",
          "kms:Decrypt",
          "kms:GenerateDataKey*",
          "kms:DescribeKey"
        ]
        Resource = aws_kms_key.eks.arn
      }
    ]
  })
}

# ──────────────────────── 3 Immutable, KMS-Encrypted ECR Repositories ────────────────────────
resource "aws_ecr_repository" "app" {
  for_each = local.ecr_repos

  name                 = each.value
  image_tag_mutability = "IMMUTABLE"
  force_delete         = true

  image_scanning_configuration {
    scan_on_push = true
  }

  encryption_configuration {
    encryption_type = "KMS"
    kms_key         = aws_kms_key.eks.arn
  }

  tags = {
    Name = each.value
  }
}

resource "aws_ecr_lifecycle_policy" "app" {
  for_each = aws_ecr_repository.app

  repository = each.value.name
  policy = jsonencode({
    rules = [{
      rulePriority = 1
      description  = "Keep last 10 images to control ECR storage cost"
      selection = {
        tagStatus   = "any"
        countType   = "imageCountMoreThan"
        countNumber = 10
      }
      action = {
        type = "expire"
      }
    }]
  })
}
