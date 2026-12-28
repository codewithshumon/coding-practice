# Kubernetes ReplicaSets (Pod Count Reconciliation)

## Short Summary (TL;DR)
* **What it is:** The lower-level Kubernetes controller responsible for keeping an **exact number of identical Pod replicas running** at all times.
* **How it works:** Watches Pods matching `spec.selector.matchLabels`; if a Pod crashes or a node dies, it launches a replacement—if too many exist, it terminates extras.
* **Real-world production use:** Created and managed **automatically by Deployments** (keeping old ReplicaSets scaled to `0` for instant rollbacks)—rarely authored directly.
* **Cost:** **`$0.00` (Free — core K8s object)**.

---

## 1. What Is a ReplicaSet?
ReplicaSets solve *availability & scaling*, while **Deployments** wrap ReplicaSets to add *versioned rollouts and rollbacks*.

---

## 2. How Does It Work?
1. **Selector Immutable Rule:** A ReplicaSet matches Pods purely via label selectors (`app: api`)—never share conflicting labels across unrelated controllers in the same namespace.
2. **During Rollouts:** `kubectl get rs` shows the active new RS (`DESIRED 3`) alongside previous RS revisions (`DESIRED 0`) ready for `rollout undo`.

---

## 3. How It Is Used in Real-World Production Apps
* **Debugging Only:** Inspect ReplicaSets when a Deployment won't scale (`kubectl describe rs <name>` reveals quota, image, or admission errors).

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
