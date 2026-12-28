# Kubernetes RBAC (Roles, ClusterRoles, Bindings & Least Privilege)

## Short Summary (TL;DR)
* **What it is:** **Role-Based Access Control** governs *who* (human user, group, or Pod **`ServiceAccount`**) can perform *which actions* (`get`, `list`, `create`, `delete`, `exec`) on *which API resources*.
* **How it works:** Purely additive (**deny by default**): define permissions in **`Role`** (namespace) or **`ClusterRole`** (cluster-wide), then attach to subjects using **`RoleBinding`** or **`ClusterRoleBinding`**.
* **Real-world production use:** Giving developers read-only access (no `secrets`!), scoping CI/operators to exact namespaces, and disabling default ServiceAccount token automounts for app Pods.
* **Cost:** **`$0.00` (Free — built into K8s API server)**.

---

## 1. Why RBAC Is Critical
Granting `cluster-admin` to every developer, CI runner, or Helm chart means one leaked token or buggy script can wipe the entire production cluster.

---

## 2. How Does It Work?
1. **Subjects:** `User`, `Group` (mapped from SSO/OIDC/AWS IAM!), and `ServiceAccount` (identities for Pods/operators).
2. **Audit Permissions Quickly:**
   * `kubectl auth can-i get secrets -n prod --as=alice`
   * `kubectl auth can-i --list -n prod --as=system:serviceaccount:app:api-sa`
3. **High-Risk Verbs to Guard:** `secrets` (`get/list`), `pods/exec` (shell into prod), `bind`/`escalate`/`impersonate`, and `*` wildcards.
4. **Hardening:** Set `automountServiceAccountToken: false` on Pods that never call the Kubernetes API, and bind AWS IAM Roles via **EKS Pod Identity / IRSA**.

---

## 3. How It Is Used in Real-World Production Apps
* **SSO Groups → RBAC:** Map Okta/GitHub/AWS SSO groups (`platform-admin`, `dev-readonly`) directly to ClusterRoles/RoleBindings—zero static kubeconfig tokens!

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
