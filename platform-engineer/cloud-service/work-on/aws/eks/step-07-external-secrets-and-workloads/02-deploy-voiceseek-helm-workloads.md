# EKS Step 7 — Mini-Step 7.2: Deploy VoiceSeek Microservices via Helm Chart

**Folder:** `eks/step-07-external-secrets-and-workloads/`  
**Cost:** `$0.00` extra (runs on existing EKS worker nodes!)  
**Previous:** [`01-install-external-secrets-operator.md`](./01-install-external-secrets-operator.md)  
**Next:** [`03-run-prisma-migration-job.md`](./03-run-prisma-migration-job.md)

---

## 1. Production Pod Hardening Standards (All 3 Services)
* **`frontend` (`:3000`)**, **`backend` (`:4000`)**, **`dialer` (`:8080`, internal `ClusterIP` only!)**
* `securityContext`: `runAsNonRoot: true`, `allowPrivilegeEscalation: false`, `capabilities.drop: ["ALL"]`, `readOnlyRootFilesystem: true` (mount `emptyDir` at `/tmp`).
* **Probes:** `startupProbe`, `readinessProbe` (`/health` or `/`), `livenessProbe`.
* **Zero-Downtime Draining:** `preStop: sleep 10` + `terminationGracePeriodSeconds: 45` so ALB drains in-flight requests/WebSockets cleanly before `SIGTERM` kills the container!
* **`requests` & `limits`:** Explicit CPU/RAM on every container (required for HPA, Karpenter bin-packing & Kyverno!).
* **Immutable SHA Tags:** Deploy tags pushed by **Jenkins** (`043699392309.dkr.ecr.us-east-2.amazonaws.com/voiceseek/<tier>:<git-sha>`).

---

## 2. Verification & Next Step
```bash
kubectl get deploy,svc,pods -n voiceseek-prod -o wide
```
Then initialize RDS tables in **[`03-run-prisma-migration-job.md`](./03-run-prisma-migration-job.md)**.
