# Amazon EKS `kubectl rollout restart`, `rollout status` & `get pods -o wide` Q&A

**Services:** Amazon EKS (`v1.37`), Kubernetes `Deployment` / `ReplicaSet` / `Pod`, `kubectl`, AWS Load Balancer Controller (`target-type: ip`), Karpenter  
**Topic:** Part-by-Part Breakdown of `kubectl rollout restart`, `kubectl rollout status --timeout`, and `kubectl get pods -o wide` — Zero-Downtime Restarts, Clearing `ProgressDeadlineExceeded`, CI/CD Rollout Verification, and Troubleshooting Gotchas

---

## Q1: What does `kubectl rollout restart deployment/dialer deployment/backend deployment/frontend -n voiceseek-prod` do under the hood — and why did we need it here?

### Short Summary

**`kubectl rollout restart`** triggers a **zero-downtime rolling restart** of multiple Deployments at once by patching a hidden timestamp annotation (`kubectl.kubernetes.io/restartedAt`) onto each Deployment's **Pod template** (`spec.template.metadata.annotations`). Because the Pod template changed, Kubernetes creates a fresh `ReplicaSet`, starts new Pods, waits until they pass `readinessProbe`, and only then terminates the old Pods.

---

### Detailed Explanation

#### 1. Part-by-Part Command Breakdown

| Part / Flag | Exact Meaning | Why It Matters |
|---|---|---|
| **`kubectl rollout`** | Subcommand group for managing Deployment/DaemonSet/StatefulSet release history (`restart`, `status`, `history`, `undo`, `pause`, `resume`). | Lets you control progressive updates safely instead of deleting Pods manually. |
| **`restart`** | Patches `spec.template.metadata.annotations["kubectl.kubernetes.io/restartedAt"]` with the current UTC timestamp. | Forces Kubernetes to spin up a new `ReplicaSet` using the deployment's rolling update strategy (`maxSurge` / `maxUnavailable`) — **no downtime**! |
| **`deployment/dialer deployment/backend deployment/frontend`** | Three target `Deployment` objects (`<kind>/<name>`), passed space-separated in a single API workflow. | Restarts all 3 VoiceSeek microservices in one command instead of running 3 separate commands. |
| **`-n voiceseek-prod`** | Target Kubernetes namespace (`--namespace`). | Prevents accidentally restarting workloads in `default` (or getting `NotFound` errors). |

#### 2. Why We Needed `rollout restart` After Fixing Missing `ServiceAccount`s

In our VoiceSeek deploy:
1. Jenkins created the `dialer`, `backend`, and `frontend` Deployments **21 hours earlier**, but failed when trying to create `backend-sa`, `dialer-sa`, and `frontend-sa` (missing `serviceaccounts` permission in the `jenkins-voiceseek-deployer` `Role`).
2. Because those `ServiceAccount`s didn't exist, the ReplicaSets sat retrying for >10 minutes (the default `progressDeadlineSeconds: 600`), so Kubernetes marked each Deployment **`ProgressDeadlineExceeded`**.
3. Even after we created the 3 `ServiceAccount`s, re-applying unchanged Deployment YAML reported `unchanged` — so `rollout status` immediately returned `error: deployment "..." exceeded its progress deadline`.
4. Running **`kubectl rollout restart`** forced a fresh Pod template revision, cleared the stale rollout state, and immediately spawned brand-new Pods bound to the newly created `ServiceAccount`s.

#### 3. `rollout restart` vs. `kubectl delete pods`

| Method | Zero Downtime? | Respects `readinessProbe`? | Creates Audit Revision? |
|---|---|---|---|
| **`kubectl rollout restart deployment/...`** | **Yes** (waits for new Pod `Ready` first!) | **Yes** | **Yes** (`restartedAt` timestamp) |
| **`kubectl delete pod ...`** | **No** (if `replicas: 1`, instant outage while new Pod starts!) | Only after deletion | No |

### Common Gotchas & Interview Takeaways

* **It does NOT pull a brand-new image tag by itself:** If your tag is `:latest` with `imagePullPolicy: IfNotPresent`, a restart may reuse the cached image on the node. Always use **immutable Git SHA tags** (like `:2986eb9`) in production!
* **Refreshing environment variables / Secrets:** When a Pod uses `envFrom: secretRef` (like our `voiceseek-app-secrets` synced by External Secrets Operator), Kubernetes does **not** automatically reload env vars inside an already-running container — `kubectl rollout restart` is the standard way to pick up rotated secret values!

---

## Q2: What does `kubectl rollout status deployment/<name> -n voiceseek-prod --timeout=...` do line by line?

### Short Summary

**`kubectl rollout status`** watches a Deployment until **all** new Pods are created, scheduled, running, and passing their **`readinessProbe`** — then exits with code `0` (success) or non-zero (failure). It is the standard **deployment gate** in CI/CD pipelines like Jenkins.

---

### Detailed Explanation

#### 1. Line-by-Line Breakdown

```bash
kubectl rollout status deployment/dialer -n voiceseek-prod --timeout=180s
kubectl rollout status deployment/backend -n voiceseek-prod --timeout=240s
kubectl rollout status deployment/frontend -n voiceseek-prod --timeout=240s
```

| Part / Flag | Exact Meaning | Why It Matters |
|---|---|---|
| **`rollout status`** | Blocks the terminal and streams progress until the latest rollout completes or fails. | Without this, `kubectl apply` returns immediately while Pods might actually be stuck in `CrashLoopBackOff` or `ImagePullBackOff`! |
| **`deployment/dialer` (`180s`)** | Watches the Go Dialer service for up to **3 minutes**. | Go compiles to a tiny static binary that boots in ~1–3 seconds, so `180s` is plenty even if a node needs to pull the image or Karpenter boots a new EC2 node (~45s). |
| **`deployment/backend` (`240s`)** | Watches NestJS Backend for up to **4 minutes**. | Node.js/NestJS + Prisma init + `initialDelaySeconds: 15` readiness probe needs slightly more startup headroom than Go. |
| **`deployment/frontend` (`240s`)** | Watches Next.js Frontend for up to **4 minutes**. | Next.js standalone server + larger container image pull (`node_modules` / `.next`) takes longer on a cold node. |
| **`--timeout=...`** | Client-side maximum wait duration for `kubectl` itself before returning an error exit code. | Prevents a Jenkins build or terminal session from hanging forever if a Deployment is broken. |

#### 2. `--timeout` vs. `progressDeadlineSeconds`

* **`--timeout=180s`:** A **client-side timer** in your `kubectl` command (`kubectl` stops waiting after 180s).
* **`progressDeadlineSeconds` (`600s` default):** A **server-side timer** on the Kubernetes Deployment itself. If a rollout makes no progress for 10 minutes, Kubernetes permanently marks the condition `ProgressDeadlineExceeded` — which makes any future `kubectl rollout status` fail **instantly** in <1s until a new rollout begins (e.g., via `rollout restart` or a new image tag).

### Common Gotchas & Interview Takeaways

* **Why we run all 3 sequentially:** If `dialer` fails to boot, `rollout status` exits immediately and stops the script before wasting another 4–8 minutes waiting on dependent services (`backend` relies on `DIALER_SERVICE_URL`).
* **Instant rollback command:** If a bad image ever fails `rollout status`, restore the previous healthy revision in seconds with:
  ```bash
  kubectl rollout undo deployment/backend -n voiceseek-prod
  ```

---

## Q3: What does `kubectl get pods -n voiceseek-prod -o wide` show (and why is `-o wide` so important on EKS)?

### Short Summary

**`kubectl get pods`** lists Pod status (`READY`, `STATUS`, `RESTARTS`, `AGE`), and adding **`-o wide`** appends extra infrastructure columns — most importantly each Pod's **private VPC IP address (`IP`)** and the exact **EC2 worker node (`NODE`)** running it.

---

### Detailed Explanation

#### Column-by-Column Reading Guide

| Column | Example | Why It Matters in EKS |
|---|---|---|
| **`NAME`** | `backend-7d8f9c6b4-x2k9p` | Identifies the exact Pod for `kubectl logs` or `kubectl describe pod`. |
| **`READY`** | `1/1` *(healthy)* vs `0/1` *(not ready)* | `0/1` while `Running` usually means **`readinessProbe` (`/health` or `/`) is failing** — ALB won't send traffic to it! |
| **`STATUS`** | `Running`, `Pending`, `ImagePullBackOff`, `CrashLoopBackOff`, `OOMKilled` | Tells you the exact lifecycle phase / failure category immediately. |
| **`RESTARTS`** | `0` *(healthy)* vs `5 (2m ago)` | Rising restarts mean the app starts and crashes (bad DB URL, missing secret, wrong port, or out-of-memory). |
| **`AGE`** | `42s` | Confirms the Pods are actually new after `rollout restart`. |
| **`IP`** *(from `-o wide`)* | `10.10.102.45` | With **`alb.ingress.kubernetes.io/target-type: ip`**, the AWS ALB registers this **exact Pod IP** directly inside its Target Group — super useful when checking EC2 → Target Groups! |
| **`NODE`** *(from `-o wide`)* | `ip-10-10-100-191.us-east-2.compute.internal` | Shows whether Pods are spread across AZs/nodes, stuck on a full node, or placed on a freshly launched **Karpenter** node! |
| **`NOMINATED NODE`** *(from `-o wide`)* | `<none>` | Non-empty during scheduling/preemption when Kubernetes is making room on a node for a `Pending` Pod. |
| **`READINESS GATES`** *(from `-o wide`)* | `1/1` *(if ALB readiness gate enabled)* | Used by AWS Load Balancer Controller to hold Pod rollout until the ALB Target Group officially reports **`Healthy`**. |

### Common Gotchas & Interview Takeaways

* **Quick Troubleshooting Ladder if `rollout status` or `get pods` looks wrong:**
  1. `kubectl describe pod <pod-name> -n voiceseek-prod | tail -n 30` → shows **Events** (`FailedScheduling`, `ImagePullBackOff`, `Unhealthy` probe).
  2. `kubectl logs <pod-name> -n voiceseek-prod --tail=50` → shows **application errors** (DB connection refused, missing env var, NestJS boot error).
  3. `kubectl logs <pod-name> -n voiceseek-prod --previous` → shows logs from the **crashed container** right before Kubernetes restarted it (`CrashLoopBackOff`).
* **Remember:** `1/1 Running` in `kubectl get pods` is **step 1**; for public traffic, also confirm **EC2 → Target Groups** shows **`Healthy`**!
