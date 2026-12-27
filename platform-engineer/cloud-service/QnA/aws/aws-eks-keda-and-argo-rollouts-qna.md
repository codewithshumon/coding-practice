# Amazon EKS KEDA & Argo Rollouts (Step 08.2) Q&A

**Services:** Amazon EKS (`v1.37`), KEDA (`kedacore/keda`), Argo Rollouts (`argo/argo-rollouts`), Kubernetes HPA, Terraform (`enable_keda`, `enable_argo_rollouts`)  
**Topic:** Event-Driven Autoscaling & Scale-to-Zero With KEDA (vs. Standard CPU HPA), Canary & Blue-Green Progressive Delivery With Argo Rollouts, and Real-World VoiceSeek Use Cases

---

## Q1: Why use KEDA (`enable_keda = true`) when Kubernetes already has HPA (`backend-hpa`, `frontend-hpa`)?

### Short Summary

Standard **HPA** only scales Pods based on **CPU or Memory** and **cannot scale to `0`**. **KEDA (Kubernetes Event-Driven Autoscaler)** scales workloads based on **real external events** — like **BullMQ/Redis queue depth**, **AWS SQS messages**, **Kafka lag**, **cron schedules**, or **HTTP request rate** — and supports **scale-to-zero (`0` replicas)** to save compute cost when idle!

---

### Detailed Explanation

#### 1. Standard HPA vs. KEDA

| Feature | Kubernetes HPA | KEDA (`ScaledObject`) |
|---|---|---|
| **Built-in Metrics** | CPU & Memory only | CPU, Memory **+ 60+ external scalers** (Redis, SQS, Kafka, Prometheus, Postgres, Cron!) |
| **Scale to Zero (`0` Pods)?** | **No** (minimum `1`) | **Yes** (`minReplicaCount: 0`!) |
| **How It Works** | Talks to `metrics-server` | Creates/manages an HPA automatically using external event metrics |
| **VoiceSeek Example** | Scales `backend` at 70% CPU | Scales AI call workers / dialer workers instantly when **BullMQ/Redis** call queue jumps from `0` → `500` jobs! |

#### 2. Simple Mental Model

* **HPA** reacts *after* a Pod is already sweating (`CPU > 70%`).
* **KEDA** reacts *immediately* when work arrives in the queue (before CPU spikes!) — and shrinks back to `0` when the queue is empty!

### Common Gotchas & Interview Takeaways

* **Don't point both a manual HPA *and* a KEDA `ScaledObject` at the same Deployment:** KEDA creates its own HPA behind the scenes — two HPAs targeting the same Deployment fight each other (`ScalingLimited` / flapping!).
* **KEDA + Karpenter together:** When KEDA scales a worker from `0 → 10` Pods and existing nodes fill up, **Karpenter** automatically launches extra EC2 nodes in ~30–45s; when the queue drains, KEDA drops to `0` and Karpenter deletes the empty EC2 nodes 30s later!

---

## Q2: What does Argo Rollouts (`enable_argo_rollouts = true`) do that normal `Deployment` RollingUpdate cannot?

### Short Summary

A standard Kubernetes `Deployment` replaces Pods blindly (all-or-nothing) as long as `readinessProbe` returns `200`. **Argo Rollouts** adds **Canary** and **Blue-Green** progressive delivery: send **5% → 25% → 50% → 100%** of real traffic to the new version, automatically check Prometheus error rates/latency (**`AnalysisTemplate`**), and **auto-rollback in seconds** if errors spike!

---

### Detailed Explanation

#### 1. Deployment Strategy Comparison

| Strategy | Traffic Shift | Auto-Rollback on `5xx` Error Spike? | Best For |
|---|---|---|---|
| **Standard `RollingUpdate`** | Uncontrolled Pod-by-Pod swap | No (only stops if readiness probe fails) | Simple apps / internal tools |
| **Blue-Green (`Argo Rollouts`)** | Instant **0% → 100%** switch (preview URL first!) | Yes (1-click instant switch back to Blue!) | Schema-sensitive apps needing zero mixed versions |
| **Canary (`Argo Rollouts`)** | **10% → pause → 50% → pause → 100%** | **Yes** (auto-aborts via Prometheus metrics!) | High-traffic production APIs & SaaS |

#### 2. Example Canary Flow for VoiceSeek Backend

```text
v1 (stable) 90% traffic ──┐
                           ├──► ALB Target Groups (weighted routing)
v2 (canary) 10% traffic ──┘
        └──► Wait 2 min & check Prometheus: 5xx rate < 1%?
                ├── YES → shift to 50% → 100% (promote v2!)
                └── NO  → instant auto-rollback to 100% v1!
```

### Common Gotchas & Interview Takeaways

* **Canary traffic splitting needs a traffic provider:** Exact percentage weights (`10%`, `25%`) work through **AWS Load Balancer Controller (`Ingress`)**, **Gateway API**, **Istio**, or **Linkerd** — plain Kubernetes `Service` only splits traffic roughly by Pod replica ratio!
* **Use `Rollout` kind instead of `Deployment`:** You swap `kind: Deployment` → `kind: Rollout` (`apiVersion: argoproj.io/v1alpha1`) and add `strategy.canary` or `strategy.blueGreen`.

---

## Q3: What does every single line of the `enable_keda` & `enable_argo_rollouts` Terraform command do?

### Short Summary

It flips both feature toggles to `true` in `terraform.tfvars`, verifies both lines changed, installs **only** those two Helm releases (`helm_release.keda[0]` and `helm_release.argo_rollouts[0]`) with your auto-refreshing `voiceseek-tf` profile, and checks that every Pod in both namespaces is `Running`.

---

### Detailed Explanation

```bash
cd /mnt/D/acoscale-company/voiceseek/eks-infra
sed -i 's/enable_keda          = false/enable_keda          = true/' terraform.tfvars
sed -i 's/enable_argo_rollouts = false/enable_argo_rollouts = true/' terraform.tfvars
grep -E 'enable_keda|enable_argo_rollouts' terraform.tfvars
export AWS_PROFILE=voiceseek-tf
terraform apply \
  -target='helm_release.keda[0]' \
  -target='helm_release.argo_rollouts[0]'
kubectl get pods -n keda
kubectl get pods -n argo-rollouts
```

| Line / Flag | Exact Meaning | Why It Matters |
|---|---|---|
| **`cd /mnt/D/acoscale-company/voiceseek/eks-infra`** | Moves into the Terraform root directory. | Ensures Terraform sees `addons-jenkins-helm.tf`, `terraform.tfvars`, and state. |
| **`sed -i 's/enable_keda          = false/...true/' terraform.tfvars`** | Replaces `false` with `true` **in place** (preserving alignment spaces from `terraform.tfvars.example`). | Enables `count = var.enable_keda ? 1 : 0` on `helm_release.keda`. |
| **`sed -i 's/enable_argo_rollouts = false/...true/' terraform.tfvars`** | Same in-place toggle for Argo Rollouts. | Enables `count = var.enable_argo_rollouts ? 1 : 0` on `helm_release.argo_rollouts`. |
| **`grep -E 'enable_keda\|enable_argo_rollouts' terraform.tfvars`** | **`-E`** enables extended regex (`\|` = OR) to display **both** lines at once. | Instant proof that both `sed` replacements actually matched before running `apply`. |
| **`export AWS_PROFILE=voiceseek-tf`** | Activates the `credential_process` AWS profile. | Keeps Terraform & `aws eks get-token` authenticated seamlessly. |
| **`terraform apply -target='helm_release.keda[0]' -target='helm_release.argo_rollouts[0]'`** | Creates **only** those 2 Helm releases (and their namespaces via `create_namespace = true`). | **`[0]`** selects the first instance of a `count` resource; single quotes prevent shell globbing; `-target` avoids refreshing `data.http.lbc_iam_policy` when local DNS is flaky. |
| **`kubectl get pods -n keda`** | Lists KEDA operator, metrics API server, and admission webhook Pods. | Confirms all KEDA Pods reach `1/1 Running` (`0` restarts). |
| **`kubectl get pods -n argo-rollouts`** | Lists the Argo Rollouts controller Pod. | Confirms Argo Rollouts is `1/1 Running` and ready to manage `Rollout` CRDs. |

---

## Q4: Why did Helm fail with `failed to download openapi: Client.Timeout`, and how does `-parallelism=1` fix it?

### Short Summary

When **two** `helm_release` resources run simultaneously from a laptop over a slower internet connection, both Helm clients download the full Kubernetes **OpenAPI schema** (several MB of JSON) from the EKS API server at the exact same time — hitting `Client.Timeout`. Running them **one at a time** (`-parallelism=1` in separate `terraform apply` calls) stops the bandwidth collision completely.

---

### Detailed Explanation

```bash
helm uninstall keda -n keda 2>/dev/null || true
helm uninstall argo-rollouts -n argo-rollouts 2>/dev/null || true
terraform apply -parallelism=1 -target='helm_release.keda[0]'
terraform apply -parallelism=1 -target='helm_release.argo_rollouts[0]'
```

| Part / Flag | Exact Meaning | Why It Matters |
|---|---|---|
| **`helm uninstall ... 2>/dev/null \|\| true`** | Removes any half-installed/failed release record if Helm created one before timing out. | Prevents `"another operation is in progress"` or `"cannot re-use a name that is still in use"` on retry. `\|\| true` avoids stopping the script if nothing was installed. |
| **`-parallelism=1`** | Limits Terraform to **1** concurrent operation instead of the default **10**. | Keeps OpenAPI downloads & Helm chart fetches sequential so slow/unstable links don't time out. |
| **Separate `terraform apply` per chart** | Installs `keda` fully first, *then* `argo-rollouts`. | Zero contention, easy to see immediately which release succeeded or failed. |

### Common Gotchas & Interview Takeaways

* **Zero cost risk on retry:** Helm `Client.Timeout` happens *on your laptop* before creating cluster workloads — no broken Pods were created.
* **Best production fix:** Run `terraform apply` from a **cloud CI runner** (GitHub Actions / Jenkins / Atlantis inside AWS) where latency to the EKS API is `< 5 ms` instead of over home Wi-Fi!


