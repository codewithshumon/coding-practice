# Kubernetes Rolling Updates (Zero-Downtime Deploys & PDBs)

## Short Summary (TL;DR)
* **What it is:** Kubernetes' default Deployment strategy that replaces old Pods with new Pods **gradually in small batches**, keeping the application available throughout every release.
* **How it works:** Controlled by `maxSurge` (extra new Pods created above desired count) and `maxUnavailable` (old Pods allowed offline). Old Pods terminate **only after new Pods pass `readinessProbe`**.
* **Real-world production use:** Shipping updates dozens of times per day with zero downtime—protected by `PodDisruptionBudget` (PDB), `preStop` hooks, and backward-compatible DB migrations.
* **Cost:** **`$0.00` (Free — built into Deployments)**.

---

## 1. Why Rolling Updates Can Still Drop Traffic
If an app ignores `SIGTERM` or closes sockets before Load Balancers/kube-proxy finish removing its IP, users see brief `502`/`504` blips even with `maxUnavailable: 0`!

---

## 2. How Does It Work?
1. **Zero-Downtime Recipe:**
   * `maxUnavailable: 0`, `maxSurge: 25%` (never dip below target capacity!)
   * Working **`readinessProbe`** + `preStop: { exec: { command: ["sleep", "5"] } }`
   * App handles **`SIGTERM`** gracefully and finishes in-flight requests
   * **Backward-compatible DB migrations** (expand-and-contract pattern, since old & new Pods run concurrently!)
2. **PDBs for Node Drains:** Set `PodDisruptionBudget` (`minAvailable: 2` or `maxUnavailable: 1`) so cluster upgrades don't evict all replicas at once.

---

## 3. How It Is Used in Real-World Production Apps
* **Rollback in 1 Second:** If error rate spikes mid-rollout, Kubernetes pauses or reverts via `kubectl rollout undo deploy/api` (or Argo Rollouts auto-rollback).

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
