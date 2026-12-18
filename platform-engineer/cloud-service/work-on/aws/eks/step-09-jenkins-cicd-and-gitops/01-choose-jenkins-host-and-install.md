# EKS Step 9 — Mini-Step 9.1: Choose Jenkins Host & Install Jenkins

**Phase:** 1 (AWS Console + CLI) | **Folder:** `eks/step-09-jenkins-cicd-and-gitops/`  
**Cost:** Option A (In-EKS Helm + EBS `gp3` PVC `10Gi`): `~$0.80/mo` prorated | Option B (Local Docker): **`$0.00`** | Option C (Dedicated EC2 `t4g.small`): `~$0.017/hr`  
**Previous:** [`../step-08-autoscaling-and-rollouts/02-configure-keda-and-canary-rollouts.md`](../step-08-autoscaling-and-rollouts/02-configure-keda-and-canary-rollouts.md)  
**Next:** [`02-configure-jenkins-credentials-and-plugins.md`](./02-configure-jenkins-credentials-and-plugins.md)

---

## 1. Option Comparison (Pick One!)

| Option | Where Jenkins Runs | Auth to ECR / EKS | Best For |
|---|---|---|---|
| **Option A (Recommended — Production)** | **Inside EKS** (`jenkins` namespace via Helm + **Kubernetes Plugin** ephemeral agent Pods) | **EKS Pod Identity** (`voiceseek-jenkins-agent-role` — **zero static keys!**) | Real-world Kubernetes DevOps portfolio & interviews |
| **Option B (Zero Extra AWS Cost)** | **Local Docker** (`docker compose` on laptop) | Local AWS profile / short-lived creds | Lowest cost, fastest testing |
| **Option C (Traditional Enterprise)** | Dedicated `t4g.small` EC2 (`voiceseek-jenkins-sg`, SSM port-forward / ALB HTTPS) | EC2 IAM Instance Profile | Multi-cluster / non-EKS CI hub |

---

## 2. Option A — Install Jenkins Controller on EKS via Helm

```bash
helm repo add jenkins https://charts.jenkins.io
helm repo update
kubectl create namespace jenkins

helm upgrade --install jenkins jenkins/jenkins \
  -n jenkins \
  --set controller.serviceType=ClusterIP \
  --set controller.installPlugins[0]=kubernetes \
  --set controller.installPlugins[1]=workflow-aggregator \
  --set controller.installPlugins[2]=git \
  --set controller.installPlugins[3]=github \
  --set controller.installPlugins[4]=pipeline-stage-view \
  --set persistence.size=10Gi \
  --set persistence.storageClass=gp3 \
  --set serviceAccount.name=jenkins-controller-sa \
  --wait

# Get initial admin password
kubectl exec -n jenkins svc/jenkins -c jenkins -- /bin/cat /run/secrets/additional/chart-admin-password; echo

# Access Jenkins UI privately (zero public exposure!)
kubectl port-forward -n jenkins svc/jenkins 8080:8080
```
Open **`http://localhost:8080`** (or expose via ALB Ingress at `https://jenkins.shumon.site` using your `*.shumon.site` ACM cert!).

---

## 3. Verification & Next Step
Confirm Jenkins UI loads and shows **`Ready`**, then go to **[`02-configure-jenkins-credentials-and-plugins.md`](./02-configure-jenkins-credentials-and-plugins.md)**.
