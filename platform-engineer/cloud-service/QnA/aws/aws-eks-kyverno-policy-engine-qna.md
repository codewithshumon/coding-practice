# Amazon EKS Kyverno Policy Engine (Step 10.1) Q&A

**Services:** Amazon EKS (`v1.37`), Kyverno (`kyverno/kyverno`), Kubernetes Admission Controllers, Terraform (`enable_kyverno`)  
**Topic:** How Kyverno Acts as a Security Guardrail on Every `kubectl apply`, High-Value Real-World Policies (Block `:latest`, Non-Root, Resource Limits, Trusted ECR Only), `Audit` vs. `Enforce` Modes, and Kyverno vs. OPA Gatekeeper

---

## Q1: What does Kyverno (`enable_kyverno = true`) actually do in an EKS cluster?

### Short Summary

**Kyverno** is a **Kubernetes-native policy engine** that hooks into the Kubernetes API server as an **admission controller**. Every time anyone (a developer, Jenkins, ArgoCD, or Helm) submits a Pod/Deployment/Ingress, Kyverno inspects it **before it runs** and can **Validate** (warn or block), **Mutate** (auto-add labels/defaults), or **Generate** (auto-create `NetworkPolicy`/quotas per new namespace)!

---

### Detailed Explanation

#### 1. How a Request Flows Through Kyverno

```text
kubectl apply / Jenkins / ArgoCD
   └──► EKS API Server (AuthN + RBAC)
           └──► Kyverno Admission Webhook (Checks ClusterPolicy!)
                   ├── Violation in `Enforce` mode → ❌ REJECTED immediately!
                   ├── Violation in `Audit` mode   → ⚠️ Allowed, logged in PolicyReport!
                   └── Compliant                   → ✅ Saved to etcd & scheduled!
```

#### 2. Top 4 Production Policies Every Team Uses

| Policy | What It Stops / Guarantees |
|---|---|
| **Disallow `:latest` tag** | Blocks mutable `:latest` images so every deploy is immutable & rollback-safe (like `:aa2b9c6`). |
| **Restrict image registries** | Only allows images from **your private AWS ECR** (`043699392309.dkr.ecr.us-east-2.amazonaws.com/*`) — blocks random untrusted Docker Hub images! |
| **Require CPU/memory requests & limits** | Stops one runaway Pod from crashing the entire node or starving Karpenter sizing. |
| **Require `runAsNonRoot: true`** | Blocks containers running as `root` (limits blast radius if an app gets exploited!). |

#### 3. Kyverno vs. OPA Gatekeeper

| Feature | Kyverno | OPA Gatekeeper |
|---|---|---|
| **Policy Language** | **Plain Kubernetes YAML** | Rego (separate DSL to learn) |
| **Can Mutate & Generate?** | **Yes** (validate + mutate + generate) | Mostly validate (+ limited mutate) |
| **Learning Curve** | Low (great for DevOps/platform teams) | Moderate–High |

### Common Gotchas & Interview Takeaways

* **Always roll out new policies in `Audit` mode first!** Turning on `Enforce` on day 1 can accidentally block system add-ons (`coredns`, `aws-node`, `jenkins` sidecars) that don't yet meet the rule — inspect `kubectl get policyreport -A` in `Audit` mode, add `exclude` rules for `kube-system` if needed, *then* flip to `Enforce`!
* **Beware `failurePolicy: Fail` on admission webhooks:** If Kyverno's own Pods go down and a policy blocks `kube-system` Pods from restarting, you can deadlock the cluster! Always exclude `kyverno` and `kube-system` namespaces in `ClusterPolicy` rules.
* **RBAC vs. Kyverno:** RBAC asks *"Are you allowed to create a Deployment?"* Kyverno asks *"Is the Deployment you're creating actually safe and compliant?"* — you need both!

---

## Q2: What does every single line of the Kyverno install command do?

### Short Summary

It flips `enable_kyverno = true` in `terraform.tfvars` (keeping IaC config synced), registers the official Kyverno Helm repository, installs Kyverno with `--disable-openapi-validation` to avoid home Wi-Fi timeouts, and verifies all Kyverno admission controller Pods reach `Running`.

---

### Detailed Explanation

```bash
sed -i 's/enable_kyverno       = false/enable_kyverno       = true/' terraform.tfvars
helm repo add kyverno https://kyverno.github.io/kyverno/
helm repo update kyverno
helm upgrade --install kyverno kyverno/kyverno \
  -n kyverno --create-namespace \
  --disable-openapi-validation \
  --timeout 10m \
  --wait
kubectl get pods -n kyverno
```

| Line / Flag | Exact Meaning | Why It Matters |
|---|---|---|
| **`sed -i 's/enable_kyverno       = false/...true/' terraform.tfvars`** | Keeps `terraform.tfvars` aligned with what's running in the cluster. | Matches desired state in Terraform. |
| **`helm repo add kyverno https://kyverno.github.io/kyverno/`** | Registers Kyverno's official Helm chart repository locally. | Needed once per laptop. |
| **`helm repo update kyverno`** | Refreshes only the `kyverno` chart index (faster than updating all repos!). | Ensures you get the latest chart metadata. |
| **`helm upgrade --install ... --disable-openapi-validation --timeout 10m --wait`** | Idempotent install skipping multi-MB OpenAPI download and waiting until Pods are Ready. | Installs fast & reliably even over slower home Wi-Fi. |
| **`kubectl get pods -n kyverno`** | Lists admission, background, cleanup, and reports controllers. | Confirms Kyverno's webhooks are healthy and ready to evaluate `ClusterPolicy` rules. |

