# GitOps (Argo CD & Flux)

## Short Summary (TL;DR)
* **What it is:** A Kubernetes deployment model where **Git is the single source of truth** for all infrastructure and application manifests—an in-cluster operator (**Argo CD** or **Flux**) continuously pulls desired state from Git and reconciles the cluster.
* **How it works:** Instead of CI pushing with `kubectl apply` / `helm upgrade`, Argo CD watches your Git repo (`Application` CRs), compares Git vs. live Kubernetes state, automatically syncs changes (`prune: true`), and reverts unauthorized manual `kubectl edit` drift (`selfHeal: true`).
* **Real-world production use:** Multi-environment EKS/AKS/GKE deployments (`dev`, `staging`, `prod`), App-of-Apps / `ApplicationSet` patterns, instant Git-revert rollbacks, and strict SOC2 auditability.
* **Cost:** **Argo CD & Flux are `$0.00` (100% Free, CNCF Graduated Open Source)**; pay only for the small Kubernetes compute running the controller Pods (`~0.5–1 vCPU`).

---

## 1. What Is GitOps?
**GitOps** applies software engineering practices (Git history, PR reviews, rollbacks) to Kubernetes operations using a **pull-based reconciliation loop**.

---

## 2. How Does It Work?
1. **Declarative Config in Git:** Helm charts, Kustomize overlays, or plain K8s YAML stored in Git.
2. **Continuous Reconciliation:** Argo CD polls Git (or receives a GitHub webhook), detects `OutOfSync`, and applies the diff.
3. **`prune` + `selfHeal`:** Deletes resources removed from Git (`prune: true`) and overwrites manual `kubectl` edits (`selfHeal: true`).

---

## 3. How It Is Used in Real-World Production Apps
* **Zero-Credential CI:** GitHub Actions / Jenkins never has `kubeconfig` for `prod`—it only pushes a `sha-<commit>` tag to Git; Argo CD inside `prod` pulls and syncs it safely.

---

## 4. What Is the Cost?
* **Argo CD / Flux:** **`$0.00` (Open Source)**.
* **Managed SaaS (optional):** Akuity (managed Argo CD) has paid plans; most teams self-host Argo CD in Kubernetes for free.
