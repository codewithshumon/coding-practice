# Kubernetes Namespaces (Logical Isolation & Multi-Tenancy)

## Short Summary (TL;DR)
* **What it is:** Virtual sub-clusters inside a single Kubernetes cluster used to isolate teams, applications, system components, and environments (`dev`, `staging`, `monitoring`).
* **How it works:** Most resources (Pods, Services, Secrets, ConfigMaps) are **namespace-scoped**, enabling per-namespace **RBAC**, **ResourceQuotas**, **LimitRanges**, and **NetworkPolicies**.
* **Real-world production use:** Separating `kube-system`, `monitoring`, `ingress`, `argocd`, and per-team/app namespaces—while keeping **`prod` and `non-prod` in separate physical clusters** for blast-radius safety!
* **Cost:** **`$0.00` (Free — core K8s object)**.

---

## 1. What Are Namespaces?
Namespaces prevent naming collisions (`api` in `team-a` vs `team-b`), organize dashboards, and attach clear security/cost/quota boundaries.

---

## 2. How Does It Work?
1. **Default Namespaces:** `default` (avoid using in prod!), `kube-system` (control plane/CNI add-ons), `kube-public`, `kube-node-lease`.
2. **Cluster-Scoped Exceptions:** Nodes, PersistentVolumes, StorageClasses, ClusterRoles, and Namespaces themselves exist cluster-wide.
3. **Cross-Namespace DNS:** Reach a service in another namespace using `<svc>.<namespace>.svc.cluster.local`.
4. **Guardrails:** Apply **ResourceQuota** (cap total CPU/RAM/Pods), **LimitRange** (default requests/limits), and **default-deny NetworkPolicy** per namespace.

---

## 3. How It Is Used in Real-World Production Apps
* **Blast-Radius Rule:** Use namespaces for teams/apps inside one cluster; use **separate clusters/AWS accounts** to isolate `staging` from `prod`.

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
