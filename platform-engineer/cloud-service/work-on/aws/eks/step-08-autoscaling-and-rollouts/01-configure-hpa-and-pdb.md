# EKS Step 8 — Mini-Step 8.1: Configure HPA & `PodDisruptionBudget` (`PDB`)

**Folder:** `eks/step-08-autoscaling-and-rollouts/`  
**Cost:** **`$0.00`** extra  
**Previous:** [`../step-07-external-secrets-and-workloads/03-run-prisma-migration-job.md`](../step-07-external-secrets-and-workloads/03-run-prisma-migration-job.md)  
**Next:** [`02-configure-keda-and-canary-rollouts.md`](./02-configure-keda-and-canary-rollouts.md)

---

## 1. `HorizontalPodAutoscaler` (`HPA`)
* Requires `metrics-server` (`kubectl top pods -n voiceseek-prod`).
* **Frontend & Backend:** `minReplicas: 2`, `maxReplicas: 6`, target CPU `65%`.
* Configure `behavior.scaleDown.stabilizationWindowSeconds: 300` (prevents thrashing!).

## 2. `PodDisruptionBudget` (`PDB`)
* Set **`minAvailable: 1`** on `frontend`, `backend`, and `dialer` so **Karpenter Spot consolidation** and **Kubernetes cluster upgrades** never evict all replicas of a service at the same time!

---

## 3. Verification & Next Step
```bash
kubectl get hpa,pdb -n voiceseek-prod
```
Then go to **[`02-configure-keda-and-canary-rollouts.md`](./02-configure-keda-and-canary-rollouts.md)**.
