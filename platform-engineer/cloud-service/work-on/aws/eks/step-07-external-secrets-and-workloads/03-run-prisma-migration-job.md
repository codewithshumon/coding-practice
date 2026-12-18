# EKS Step 7 — Mini-Step 7.3: Run Prisma DB Migration as a Kubernetes `Job`

**Folder:** `eks/step-07-external-secrets-and-workloads/`  
**Cost:** **`$0.00`** (one-shot Job Pod runs inside private EKS subnets & exits!)  
**Previous:** [`02-deploy-voiceseek-helm-workloads.md`](./02-deploy-voiceseek-helm-workloads.md)  
**Next:** [`../step-08-autoscaling-and-rollouts/01-configure-hpa-and-pdb.md`](../step-08-autoscaling-and-rollouts/01-configure-hpa-and-pdb.md)

---

## 1. Why a Kubernetes `Job` (Not `initContainer`!)
* Running `prisma db push` / `prisma migrate deploy` inside an `initContainer` causes **race conditions** when scaling multiple Backend Pods simultaneously!
* A dedicated **Kubernetes `Job`** (`backoffLimit: 1`, `helm.sh/hook: pre-upgrade,pre-install` or ArgoCD `PreSync` hook) executes schema migrations **exactly once** safely before new Backend Pods start!

## 2. Verify Migration Output
```bash
kubectl logs job/voiceseek-prisma-migrate -n voiceseek-prod
curl -sS https://voiceseek.shumon.site/health
```
Confirm `{"status":"ok","db":"connected","redis":"connected","dialer":"connected"}`, then go to **[`../step-08-autoscaling-and-rollouts/01-configure-hpa-and-pdb.md`](../step-08-autoscaling-and-rollouts/01-configure-hpa-and-pdb.md)**.
