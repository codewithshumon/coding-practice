locals {
  app_namespace = "${var.project_name}-${var.environment}"
}

# ──────────────────────── App Namespace & RDS TLS CA Bundle (Phase 1 Fix!) ────────────────────────
resource "kubernetes_namespace_v1" "voiceseek_prod" {
  metadata {
    name = local.app_namespace
  }

  depends_on = [aws_eks_node_group.system]
}

data "http" "rds_ca_bundle" {
  url = "https://truststore.pki.rds.amazonaws.com/${var.aws_region}/${var.aws_region}-bundle.pem"
}

resource "kubernetes_config_map_v1" "rds_ca_bundle" {
  metadata {
    name      = "rds-ca-bundle"
    namespace = kubernetes_namespace_v1.voiceseek_prod.metadata[0].name
  }

  data = {
    "${var.aws_region}-bundle.pem" = data.http.rds_ca_bundle.response_body
  }
}

# ──────────────────────── Default KMS-Encrypted gp3 StorageClass ────────────────────────
resource "kubernetes_storage_class_v1" "gp3" {
  metadata {
    name = "gp3"
    annotations = {
      "storageclass.kubernetes.io/is-default-class" = "true"
    }
  }

  storage_provisioner    = "ebs.csi.aws.com"
  volume_binding_mode    = "WaitForFirstConsumer"
  allow_volume_expansion = true

  parameters = {
    type      = "gp3"
    encrypted = "true"
    kmsKeyId  = aws_kms_key.eks.arn
  }

  depends_on = [aws_eks_addon.ebs_csi]
}

# ──────────────────────── Karpenter Controller (OCI Registry) ────────────────────────
resource "helm_release" "karpenter" {
  name             = "karpenter"
  repository       = "oci://public.ecr.aws/karpenter"
  chart            = "karpenter"
  version          = var.karpenter_version
  namespace        = "karpenter"
  create_namespace = true
  wait             = true
  timeout          = 300

  set {
    name  = "settings.clusterName"
    value = aws_eks_cluster.this.name
  }
  set {
    name  = "settings.clusterEndpoint"
    value = aws_eks_cluster.this.endpoint
  }
  set {
    name  = "serviceAccount.name"
    value = "karpenter"
  }
  set {
    name  = "replicas"
    value = "1"
  }

  depends_on = [
    aws_eks_node_group.system,
    aws_eks_addon.pod_identity_agent,
    aws_eks_pod_identity_association.this,
  ]
}

# Note: On a fresh empty AWS account, apply in two stages so Karpenter/ESO CRDs exist before
# planning kubernetes_manifest resources (e.g., -target=helm_release.karpenter -target=helm_release.external_secrets).
resource "kubernetes_manifest" "karpenter_node_class" {
  manifest = {
    apiVersion = "karpenter.k8s.aws/v1"
    kind       = "EC2NodeClass"
    metadata = {
      name = "${var.project_name}-default"
    }
    spec = {
      role = aws_iam_role.karpenter_node.name
      amiSelectorTerms = [{
        alias = "al2023@latest"
      }]
      subnetSelectorTerms = [{
        tags = { "karpenter.sh/discovery" = var.cluster_name }
      }]
      securityGroupSelectorTerms = [{
        tags = { "karpenter.sh/discovery" = var.cluster_name }
      }]
    }
  }

  depends_on = [helm_release.karpenter, aws_ec2_tag.cluster_sg_karpenter]
}

resource "kubernetes_manifest" "karpenter_node_pool" {
  manifest = {
    apiVersion = "karpenter.sh/v1"
    kind       = "NodePool"
    metadata = {
      name = "${var.project_name}-apps"
    }
    spec = {
      template = {
        spec = {
          nodeClassRef = {
            group = "karpenter.k8s.aws"
            kind  = "EC2NodeClass"
            name  = "${var.project_name}-default"
          }
          requirements = [
            {
              key      = "kubernetes.io/arch"
              operator = "In"
              values   = ["amd64"]
            },
            {
              key      = "karpenter.sh/capacity-type"
              operator = "In"
              values   = ["on-demand"]
            },
            {
              key      = "node.kubernetes.io/instance-type"
              operator = "In"
              values   = var.karpenter_instance_types
            }
          ]
        }
      }
      disruption = {
        consolidationPolicy = "WhenEmptyOrUnderutilized"
        consolidateAfter    = "30s"
      }
      limits = {
        cpu    = "8"
        memory = "16Gi"
      }
    }
  }

  depends_on = [kubernetes_manifest.karpenter_node_class]
}

# ──────────────────────── AWS Load Balancer Controller ────────────────────────
resource "helm_release" "aws_lbc" {
  name       = "aws-load-balancer-controller"
  repository = "https://aws.github.io/eks-charts"
  chart      = "aws-load-balancer-controller"
  namespace  = "kube-system"
  wait       = true
  timeout    = 300

  set {
    name  = "clusterName"
    value = aws_eks_cluster.this.name
  }
  set {
    name  = "serviceAccount.create"
    value = "true"
  }
  set {
    name  = "serviceAccount.name"
    value = "aws-load-balancer-controller"
  }
  set {
    name  = "region"
    value = var.aws_region
  }
  set {
    name  = "vpcId"
    value = aws_vpc.this.id
  }
  set {
    name  = "replicaCount"
    value = "1"
  }

  depends_on = [
    aws_eks_node_group.system,
    aws_eks_addon.pod_identity_agent,
    aws_eks_pod_identity_association.this,
  ]
}

# ──────────────────────── External Secrets Operator + Secret Sync ────────────────────────
resource "helm_release" "external_secrets" {
  name             = "external-secrets"
  repository       = "https://charts.external-secrets.io"
  chart            = "external-secrets"
  namespace        = "external-secrets"
  create_namespace = true
  wait             = true
  timeout          = 300

  set {
    name  = "installCRDs"
    value = "true"
  }

  depends_on = [
    aws_eks_node_group.system,
    aws_eks_addon.pod_identity_agent,
    aws_eks_pod_identity_association.this,
  ]
}

resource "kubernetes_manifest" "cluster_secret_store" {
  manifest = {
    apiVersion = "external-secrets.io/v1"
    kind       = "ClusterSecretStore"
    metadata = {
      name = "aws-secretsmanager"
    }
    spec = {
      provider = {
        aws = {
          service = "SecretsManager"
          region  = var.aws_region
        }
      }
    }
  }

  depends_on = [helm_release.external_secrets]
}

resource "kubernetes_manifest" "external_secret" {
  manifest = {
    apiVersion = "external-secrets.io/v1"
    kind       = "ExternalSecret"
    metadata = {
      name      = "${var.project_name}-app-secrets"
      namespace = kubernetes_namespace_v1.voiceseek_prod.metadata[0].name
    }
    spec = {
      refreshInterval = "1h"
      secretStoreRef = {
        name = "aws-secretsmanager"
        kind = "ClusterSecretStore"
      }
      target = {
        name           = "${var.project_name}-app-secrets"
        creationPolicy = "Owner"
      }
      dataFrom = [
        { extract = { key = aws_secretsmanager_secret.db.name } },
        { extract = { key = aws_secretsmanager_secret.redis.name } },
        { extract = { key = aws_secretsmanager_secret.jwt.name } },
        { extract = { key = aws_secretsmanager_secret.telephony.name } },
      ]
    }
  }

  depends_on = [
    kubernetes_manifest.cluster_secret_store,
    aws_secretsmanager_secret_version.db,
    aws_secretsmanager_secret_version.redis,
    aws_secretsmanager_secret_version.jwt,
    aws_secretsmanager_secret_version.telephony,
  ]
}

# ──────────────────────── Jenkins Controller + Fixed RBAC Role ────────────────────────
resource "helm_release" "jenkins" {
  count = var.enable_jenkins ? 1 : 0

  name             = "jenkins"
  repository       = "https://charts.jenkins.io"
  chart            = "jenkins"
  namespace        = "jenkins"
  create_namespace = true
  wait             = true
  timeout          = 600

  set {
    name  = "controller.serviceType"
    value = "ClusterIP"
  }
  set {
    name  = "controller.resources.requests.cpu"
    value = "250m"
  }
  set {
    name  = "controller.resources.requests.memory"
    value = "512Mi"
  }
  set {
    name  = "controller.resources.limits.memory"
    value = "1536Mi"
  }
  set {
    name  = "controller.installPlugins[0]"
    value = "kubernetes"
  }
  set {
    name  = "controller.installPlugins[1]"
    value = "workflow-aggregator"
  }
  set {
    name  = "controller.installPlugins[2]"
    value = "git"
  }
  set {
    name  = "controller.installPlugins[3]"
    value = "github"
  }
  set {
    name  = "controller.installPlugins[4]"
    value = "pipeline-stage-view"
  }
  set {
    name  = "persistence.size"
    value = "10Gi"
  }
  set {
    name  = "persistence.storageClass"
    value = "gp3"
  }
  set {
    name  = "serviceAccount.name"
    value = "jenkins-controller-sa"
  }
  set {
    name  = "rbac.create"
    value = "true"
  }

  depends_on = [kubernetes_storage_class_v1.gp3]
}

resource "kubernetes_service_account_v1" "jenkins_agent" {
  count = var.enable_jenkins ? 1 : 0

  metadata {
    name      = "jenkins-agent-sa"
    namespace = "jenkins"
  }

  depends_on = [helm_release.jenkins]
}

# Phase 1 fix baked in Day 1: includes `serviceaccounts` so Deploy stage creates app SAs cleanly!
resource "kubernetes_role_v1" "jenkins_deployer" {
  count = var.enable_jenkins ? 1 : 0

  metadata {
    name      = "jenkins-voiceseek-deployer"
    namespace = kubernetes_namespace_v1.voiceseek_prod.metadata[0].name
  }

  rule {
    api_groups = ["", "apps", "batch", "networking.k8s.io", "autoscaling", "policy"]
    resources = [
      "serviceaccounts",
      "pods",
      "pods/log",
      "services",
      "configmaps",
      "secrets",
      "deployments",
      "replicasets",
      "jobs",
      "ingresses",
      "horizontalpodautoscalers",
      "poddisruptionbudgets",
    ]
    verbs = ["get", "list", "watch", "create", "update", "patch", "delete"]
  }
}

resource "kubernetes_role_binding_v1" "jenkins_deployer" {
  count = var.enable_jenkins ? 1 : 0

  metadata {
    name      = "jenkins-voiceseek-deployer"
    namespace = kubernetes_namespace_v1.voiceseek_prod.metadata[0].name
  }

  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "Role"
    name      = kubernetes_role_v1.jenkins_deployer[0].metadata[0].name
  }

  subject {
    kind      = "ServiceAccount"
    name      = "jenkins-agent-sa"
    namespace = "jenkins"
  }
}

# Optional shared-ALB HTTPS Ingress for instant GitHub webhooks ($0 extra ALB cost!).
resource "kubernetes_ingress_v1" "jenkins" {
  count = var.enable_jenkins && var.enable_jenkins_ingress ? 1 : 0

  metadata {
    name      = "jenkins-ingress"
    namespace = "jenkins"
    annotations = {
      "alb.ingress.kubernetes.io/group.name"       = "voiceseek-shared"
      "alb.ingress.kubernetes.io/scheme"           = "internet-facing"
      "alb.ingress.kubernetes.io/target-type"      = "ip"
      "alb.ingress.kubernetes.io/listen-ports"     = "[{\"HTTP\": 80}, {\"HTTPS\": 443}]"
      "alb.ingress.kubernetes.io/ssl-redirect"     = "443"
      "alb.ingress.kubernetes.io/certificate-arn"  = var.acm_certificate_arn
      "alb.ingress.kubernetes.io/healthcheck-path" = "/login"
      "alb.ingress.kubernetes.io/success-codes"    = "200,403"
    }
  }

  spec {
    ingress_class_name = "alb"
    rule {
      host = var.jenkins_domain_name
      http {
        path {
          path      = "/"
          path_type = "Prefix"
          backend {
            service {
              name = "jenkins"
              port {
                number = 8080
              }
            }
          }
        }
      }
    }
  }

  depends_on = [helm_release.jenkins, helm_release.aws_lbc]
}

# ──────────────────────── Optional Phase 3 Stacks (Steps 08.2, 09.4 & 10!) ────────────────────────
resource "helm_release" "keda" {
  count = var.enable_keda ? 1 : 0

  name             = "keda"
  repository       = "https://kedacore.github.io/charts"
  chart            = "keda"
  namespace        = "keda"
  create_namespace = true
  wait             = true
  timeout          = 300

  depends_on = [aws_eks_node_group.system]
}

resource "helm_release" "argo_rollouts" {
  count = var.enable_argo_rollouts ? 1 : 0

  name             = "argo-rollouts"
  repository       = "https://argoproj.github.io/argo-helm"
  chart            = "argo-rollouts"
  namespace        = "argo-rollouts"
  create_namespace = true
  wait             = true
  timeout          = 300

  depends_on = [aws_eks_node_group.system]
}

resource "helm_release" "argocd" {
  count = var.enable_argocd ? 1 : 0

  name                       = "argocd"
  repository                 = "https://argoproj.github.io/argo-helm"
  chart                      = "argo-cd"
  namespace                  = "argocd"
  create_namespace           = true
  disable_openapi_validation = true
  wait                       = true
  timeout                    = 600

  depends_on = [aws_eks_node_group.system]
}

resource "helm_release" "kyverno" {
  count = var.enable_kyverno ? 1 : 0

  name                       = "kyverno"
  repository                 = "https://kyverno.github.io/kyverno/"
  chart                      = "kyverno"
  namespace                  = "kyverno"
  create_namespace           = true
  disable_openapi_validation = true
  wait                       = true
  timeout                    = 600

  depends_on = [aws_eks_node_group.system]
}

resource "helm_release" "kube_prometheus_stack" {
  count = var.enable_observability ? 1 : 0

  name                       = "kube-prometheus-stack"
  repository                 = "https://prometheus-community.github.io/helm-charts"
  chart                      = "kube-prometheus-stack"
  namespace                  = "monitoring"
  create_namespace           = true
  disable_openapi_validation = true
  wait                       = true
  timeout                    = 600

  set {
    name  = "prometheus.prometheusSpec.retention"
    value = "3d"
  }

  depends_on = [kubernetes_storage_class_v1.gp3]
}

resource "helm_release" "loki" {
  count = var.enable_observability ? 1 : 0

  name                       = "loki"
  repository                 = "https://grafana.github.io/helm-charts"
  chart                      = "loki"
  namespace                  = "monitoring"
  create_namespace           = true
  disable_openapi_validation = true
  wait                       = true
  timeout                    = 600

  set {
    name  = "deploymentMode"
    value = "SingleBinary"
  }
  set {
    name  = "singleBinary.replicas"
    value = "1"
  }

  depends_on = [helm_release.kube_prometheus_stack]
}
