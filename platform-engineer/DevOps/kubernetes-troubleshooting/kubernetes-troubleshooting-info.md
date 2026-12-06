# Kubernetes Troubleshooting (Production Triage Playbook)

## Short Summary (TL;DR)
* **What it is:** The systematic real-world triage workflow for diagnosing **broken Pods, failed rollouts, networking errors (`502`/`503`/`504`), and node evictions** in Kubernetes (`EKS`, `AKS`, `GKE`, `kind`).
* **How it works:** Always follow the 4-command triage funnel: **`kubectl get pods -n <ns>`** $\rightarrow$ **`kubectl describe pod <pod> -n <ns>`** (read `Events` at the bottom!) $\rightarrow$ **`kubectl logs <pod> -n <ns> --previous`** $\rightarrow$ **`kubectl get events -n <ns> --sort-by='.lastTimestamp'`**.
* **Real-world production use:** Cuts incident MTTR during deployments or outages by immediately separating image/config errors (`ImagePullBackOff`, `CreateContainerConfigError`), app crashes (`CrashLoopBackOff`, `OOMKilled`), scheduling blocks (`Pending`), and Ingress/Service mismatches (`503`).
* **Cost:** **`$0.00` (Built-in `kubectl` + `kubectl debug` ephemeral containers)**; prevents prolonged customer-facing downtime.

---

## 1. Pod Failure States & Exact Root Causes

| Status / Error | Root Cause | Exact Fix |
| :--- | :--- | :--- |
| **`CreateContainerConfigError`** | Missing `Secret`/`ConfigMap` key, OR `runAsNonRoot: true` with non-numeric `USER appuser` in `Dockerfile` | Create missing Secret/ConfigMap, or set numeric `runAsUser: 1000` / `USER 10001` |
| **`ImagePullBackOff` / `ErrImagePull`** | Wrong image/tag, private ECR/ACR auth failure, or `containerd` registry config error | Verify image tag exists; attach ECR/ACR IAM pull role (`AcrPull`) or `imagePullSecret` |
| **`CrashLoopBackOff`** | App starts and exits immediately (missing env var, DB unreachable, syntax error) | Run `kubectl logs <pod> --previous` to see the exact startup crash stack trace |
| **`OOMKilled` (Exit Code `137`)** | Container exceeded `resources.limits.memory` (memory leak or limit set too low) | Increase `limits.memory` or fix memory leak (Node `--max-old-space-size`, Python workers) |
| **`Pending`** | Insufficient CPU/RAM on nodes, `ResourceQuota` exceeded, missing `PVC`, or `nodeSelector`/taint mismatch | Check `kubectl describe pod` `Events` $\rightarrow$ scale nodes (Karpenter) or raise quota |
| **`Evicted` (`DiskPressure`)** | Node root disk or `/var/log` filled up (`>85%`) | Clean unused images/logs; use `emptyDir.sizeLimit` and log rotation |
| **`0/1 Running` + `503` at Ingress** | Container is up, **but `readinessProbe` (`/health`) is failing**, so `Service` has `0` Endpoints | Run `kubectl get endpoints <svc> -n <ns>` and check `/health` logs or probe port |

---

## 2. Essential Live Triage Commands
```bash
kubectl get pods,events -n prod --sort-by='.lastTimestamp'
kubectl describe pod <pod-name> -n prod
kubectl logs <pod-name> -n prod --previous --tail=100
kubectl get endpoints <service-name> -n prod
kubectl debug -it <pod-name> -n prod --image=nicolaka/netshoot
```
