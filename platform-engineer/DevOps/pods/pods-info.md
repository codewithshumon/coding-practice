# Kubernetes Pods (Lifecycle, Sidecars & Init Containers)

## Short Summary (TL;DR)
* **What it is:** The smallest deployable unit in Kubernetes—wrapping one (or tightly coupled) containers that share a **single network IP/namespace**, IPC, and optional volumes.
* **How it works:** Scheduled onto one node; ephemeral by design (never recreated in place if dead). Supports **init containers** (run-to-completion setup) and **sidecar containers** (proxies, log shippers).
* **Real-world production use:** Never run bare standalone Pods in prod—always manage them via **Deployments**, **StatefulSets**, **DaemonSets**, or **Jobs** so controllers auto-heal them.
* **Cost:** **`$0.00` (Free — core K8s object)**; billed by underlying worker node compute.

---

## 1. What Is a Pod?
Containers inside one Pod reach each other over `localhost:<port>` and share mounted volumes—making sidecar patterns (Envoy proxy, Fluent Bit, Vault Agent) seamless.

---

## 2. How Does It Work?
1. **Phases:** `Pending` (scheduling/pulling image) → `Running` → `Succeeded` / `Failed` / `Unknown`.
2. **Lifecycle Hooks:** `initContainers` run sequentially before main app (e.g., wait for DB); `preStop` sleep hooks drain LB endpoints gracefully before `SIGTERM`.
3. **Ephemeral Debug:** `kubectl debug -it <pod> --image=nicolaka/netshoot` inspects distroless Pods without restarting them.

---

## 3. How It Is Used in Real-World Production Apps
* **Stateless APIs:** One primary container per Pod scaled horizontally by a Deployment + HPA, with `topologySpreadConstraints` across AZs.

---

## 4. What Is the Cost?
* **`$0.00` (Core K8s primitive)**.
