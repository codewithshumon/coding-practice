# Argo CD (Declarative GitOps for Kubernetes)

## Short Summary (TL;DR)
* **What it is:** A CNCF Graduated **declarative GitOps continuous delivery tool for Kubernetes**—continuously syncs Helm charts, Kustomize, or YAML from Git into one or more Kubernetes clusters.
* **How it works:** Runs inside the `argocd` namespace, watches `Application` / `ApplicationSet` CRs pointing to a Git repo (`source`) and cluster/namespace (`destination`), detects `OutOfSync` diffs, auto-prunes deleted resources (`prune: true`), and auto-reverts manual `kubectl edit` drift (`selfHeal: true`).
* **Real-world production use:** Powers zero-credential CD across `dev`, `staging`, and `prod` EKS/AKS/GKE clusters with SSO/RBAC, webhook instant syncs, and 1-click Git-revert rollbacks.
* **Cost:** **`$0.00` (100% Free & Open Source)**; pay only for the lightweight Kubernetes Pods running Argo CD (`~0.5–1 vCPU`).

---

## 1. What Is Argo CD?
**Argo CD** implements pull-based GitOps: instead of CI pushing into your cluster with admin credentials, Argo CD sits *inside* the cluster and pulls desired state from Git.

---

## 2. How Does It Work?
1. **Application CR (`argoproj.io/v1alpha1`):** Connects `source` (Git repo, branch/tag, Helm `valueFiles`/`parameters`) to `destination` (cluster + namespace).
2. **Automated Sync & Self-Heal:** `prune: true` cleans up resources deleted from Git; `selfHeal: true` overwrites manual `kubectl` drift within seconds.
3. **Server-Side Apply:** Modern Argo CD installs use `kubectl apply --server-side` (because Argo CD CRDs exceed 256 KB).

---

## 3. How It Is Used in Real-World Production Apps
* **App-of-Apps / `ApplicationSet`:** Automatically generates `Application`s for every environment or microservice from one template, paired with **Argo Rollouts** for Canary deployments.

---

## 4. What Is the Cost?
* **Argo CD (Self-Hosted):** **`$0.00` (Free)**.
