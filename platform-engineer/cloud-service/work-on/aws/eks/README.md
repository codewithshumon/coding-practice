# VoiceSeek on Amazon EKS + Jenkins — Master Step-by-Step Guide Index

**Region:** `us-east-2` (Ohio) | **Account:** `043699392309` | **Domain:** `https://voiceseek.shumon.site`  
**CI/CD Engine:** **Jenkins** (Declarative `Jenkinsfile` → Rootless BuildKit → Amazon ECR → Trivy + Cosign → Helm / ArgoCD GitOps)  
**Architecture Blueprint:** [`voiceseek-eks-complete-runbook.md`](./voiceseek-eks-complete-runbook.md)  
**Reusable `$0.00` Prerequisites Already Live:**
- Wildcard ACM Certificate (`shumon.site` / `*.shumon.site`): `arn:aws:acm:us-east-2:043699392309:certificate/e6fc8712-45f4-45dc-8948-db01464c5246`
- GitHub Connection (`voiceseek-github-conn`): `arn:aws:codeconnections:us-east-2:043699392309:connection/c59a3675-249b-4e79-9e25-d07c1c5dbbbe`

> **3-Phase Learning Plan:**
> 1. **Phase 1 (Console + CLI):** Build **EKS + Jenkins** completely screen-by-screen (`step-00` → `step-10` + `step-11/01`).
> 2. **Phase 2 (Full Teardown → `$0.00/hr`):** Destroy every AWS resource and run the zero-leftover sweep (`step-11/02`).
> 3. **Phase 3 (Terraform IaC Rebuild):** Rebuild the entire EKS + Jenkins stack from scratch using Terraform step-by-step (`step-11/03`).

> **Cost Alert:** Unlike EC2 Free Tier, the **EKS Control Plane meters `$0.10/hr` (`~$2.40/day`)** immediately upon creation (always pick a **Standard Support** K8s version, never Extended Support which costs `$0.60/hr`!).

---

## Complete Step & Mini-Step Roadmap (`12` Step Folders, `34` Mini-Steps)

| Phase | Step | Folder | Mini-Step Files | Cost Impact |
|---|---|---|---|---|
| **1** | **0** | [`step-00-budget-and-prereqs/`](./step-00-budget-and-prereqs/) | [`01-create-billing-budget-and-sns.md`](./step-00-budget-and-prereqs/01-create-billing-budget-and-sns.md) · [`02-install-eks-cli-tools.md`](./step-00-budget-and-prereqs/02-install-eks-cli-tools.md) | **`$0.00`** |
| **1** | **1** | [`step-01-eks-vpc-and-subnets/`](./step-01-eks-vpc-and-subnets/) | [`01-vpc-cidr-and-subnets.md`](./step-01-eks-vpc-and-subnets/01-vpc-cidr-and-subnets.md) · [`02-subnet-tags-and-nat-gateway.md`](./step-01-eks-vpc-and-subnets/02-subnet-tags-and-nat-gateway.md) · [`03-vpc-endpoints-and-flow-logs.md`](./step-01-eks-vpc-and-subnets/03-vpc-endpoints-and-flow-logs.md) | `~$0.045/hr`+ |
| **1** | **2** | [`step-02-eks-control-plane-and-addons/`](./step-02-eks-control-plane-and-addons/) | [`01-kms-key-and-cluster-iam-role.md`](./step-02-eks-control-plane-and-addons/01-kms-key-and-cluster-iam-role.md) · [`02-create-eks-cluster-control-plane.md`](./step-02-eks-control-plane-and-addons/02-create-eks-cluster-control-plane.md) · [`03-configure-access-entries-and-kubeconfig.md`](./step-02-eks-control-plane-and-addons/03-configure-access-entries-and-kubeconfig.md) · [`04-install-managed-eks-addons.md`](./step-02-eks-control-plane-and-addons/04-install-managed-eks-addons.md) | **`$0.10/hr`** (Control Plane) |
| **1** | **3** | [`step-03-compute-nodes-and-karpenter/`](./step-03-compute-nodes-and-karpenter/) | [`01-create-system-node-group.md`](./step-03-compute-nodes-and-karpenter/01-create-system-node-group.md) · [`02-install-karpenter-controller.md`](./step-03-compute-nodes-and-karpenter/02-install-karpenter-controller.md) · [`03-configure-ec2nodeclass-and-nodepool.md`](./step-03-compute-nodes-and-karpenter/03-configure-ec2nodeclass-and-nodepool.md) | `~$0.03–$0.08/hr` |
| **1** | **4** | [`step-04-iam-pod-identity-and-irsa/`](./step-04-iam-pod-identity-and-irsa/) | [`01-enable-pod-identity-agent-and-roles.md`](./step-04-iam-pod-identity-and-irsa/01-enable-pod-identity-agent-and-roles.md) · [`02-bind-microservice-service-accounts.md`](./step-04-iam-pod-identity-and-irsa/02-bind-microservice-service-accounts.md) | `$0.00` |
| **1** | **5** | [`step-05-data-tier-and-ecr/`](./step-05-data-tier-and-ecr/) | [`01-create-ecr-repositories.md`](./step-05-data-tier-and-ecr/01-create-ecr-repositories.md) · [`02-create-rds-and-valkey-in-data-subnets.md`](./step-05-data-tier-and-ecr/02-create-rds-and-valkey-in-data-subnets.md) · [`03-create-secrets-and-s3-media.md`](./step-05-data-tier-and-ecr/03-create-secrets-and-s3-media.md) | `~$0.03/hr` + storage |
| **1** | **6** | [`step-06-ingress-alb-waf-and-dns/`](./step-06-ingress-alb-waf-and-dns/) | [`01-install-aws-load-balancer-controller.md`](./step-06-ingress-alb-waf-and-dns/01-install-aws-load-balancer-controller.md) · [`02-attach-acm-waf-and-ingress.md`](./step-06-ingress-alb-waf-and-dns/02-attach-acm-waf-and-ingress.md) · [`03-cutover-dns-and-verify-https.md`](./step-06-ingress-alb-waf-and-dns/03-cutover-dns-and-verify-https.md) | `~$0.035/hr` |
| **1** | **7** | [`step-07-external-secrets-and-workloads/`](./step-07-external-secrets-and-workloads/) | [`01-install-external-secrets-operator.md`](./step-07-external-secrets-and-workloads/01-install-external-secrets-operator.md) · [`02-deploy-voiceseek-helm-workloads.md`](./step-07-external-secrets-and-workloads/02-deploy-voiceseek-helm-workloads.md) · [`03-run-prisma-migration-job.md`](./step-07-external-secrets-and-workloads/03-run-prisma-migration-job.md) | `$0.00` extra |
| **1** | **8** | [`step-08-autoscaling-and-rollouts/`](./step-08-autoscaling-and-rollouts/) | [`01-configure-hpa-and-pdb.md`](./step-08-autoscaling-and-rollouts/01-configure-hpa-and-pdb.md) · [`02-configure-keda-and-canary-rollouts.md`](./step-08-autoscaling-and-rollouts/02-configure-keda-and-canary-rollouts.md) | `$0.00` extra |
| **1** | **9** | [`step-09-jenkins-cicd-and-gitops/`](./step-09-jenkins-cicd-and-gitops/) | [`01-choose-jenkins-host-and-install.md`](./step-09-jenkins-cicd-and-gitops/01-choose-jenkins-host-and-install.md) · [`02-configure-jenkins-credentials-and-plugins.md`](./step-09-jenkins-cicd-and-gitops/02-configure-jenkins-credentials-and-plugins.md) · [`03-create-declarative-jenkinsfile-and-ecr-push.md`](./step-09-jenkins-cicd-and-gitops/03-create-declarative-jenkinsfile-and-ecr-push.md) · [`04-wire-github-webhook-and-argocd-gitops.md`](./step-09-jenkins-cicd-and-gitops/04-wire-github-webhook-and-argocd-gitops.md) | `$0.00` (local) / PVC (in-EKS) |
| **1** | **10** | [`step-10-policy-security-and-observability/`](./step-10-policy-security-and-observability/) | [`01-kyverno-policies-and-networkpolicy.md`](./step-10-policy-security-and-observability/01-kyverno-policies-and-networkpolicy.md) · [`02-prometheus-grafana-loki-and-alarms.md`](./step-10-policy-security-and-observability/02-prometheus-grafana-loki-and-alarms.md) | `$0.00`–low EBS |
| **1 / 2 / 3** | **11** | [`step-11-upgrades-dr-terraform-and-teardown/`](./step-11-upgrades-dr-terraform-and-teardown/) | [`01-eks-terraform-blueprint-and-finops.md`](./step-11-upgrades-dr-terraform-and-teardown/01-eks-terraform-blueprint-and-finops.md) · [`02-complete-eks-teardown-cost-control.md`](./step-11-upgrades-dr-terraform-and-teardown/02-complete-eks-teardown-cost-control.md) · [`03-phase-3-terraform-eks-rebuild-roadmap.md`](./step-11-upgrades-dr-terraform-and-teardown/03-phase-3-terraform-eks-rebuild-roadmap.md) | Returns to **`$0.00/hr`**, then TF rebuild |

---

## Execution Rules
* **Strictly one mini-step at a time:** Confirm screenshot or CLI output after each mini-step before moving forward.
* **Jenkins replaces CodePipeline everywhere** in this track — keeping **EKS Pod Identity**, **Amazon ECR**, **Trivy**, **Cosign**, and **Helm / ArgoCD**.
* **Q&A Files:** Proposed & written only after your explicit `"yes"` inside `platform-engineer/cloud-service/QnA/aws/`.
