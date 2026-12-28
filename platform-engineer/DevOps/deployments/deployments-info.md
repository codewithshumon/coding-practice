# Kubernetes Deployments (Declarative Stateless Workloads)

## Short Summary (TL;DR)
* **What it is:** The standard Kubernetes controller for running **stateless applications** (APIs, web apps, workers) with declarative replicas, rolling updates, self-healing, and instant rollbacks.
* **How it works:** Manages versioned **ReplicaSets**; updating the Pod template (image tag, env) creates a new ReplicaSet and gradually shifts Pods over using `maxSurge` / `maxUnavailable`.
* **Real-world production use:** Running `replicas: 3+` across Availability Zones with `PodDisruptionBudget`, resource requests/limits, readiness probes, and GitOps-managed updates.
* **Cost:** **`$0.00` (Free — core K8s object)**.

---

## 1. What Is a Deployment?
A Deployment lets you declare *desired state* ("run 4 replicas of `api:sha-abc`") and Kubernetes continuously reconciles crashes, node failures, and version upgrades automatically.

---

## 2. How Does It Work?
1. **Hierarchy:** `Deployment` → manages `ReplicaSet`s → create/delete `Pod`s.
2. **Rollout Commands:** `kubectl rollout status deploy/api`, `rollout history deploy/api`, `rollout undo deploy/api` (instant revert to previous ReplicaSet), `rollout restart deploy/api`.
3. **Safe Defaults:** Set `revisionHistoryLimit: 5`, `strategy.type: RollingUpdate`, and `maxUnavailable: 0` for zero-downtime swaps.

---

## 3. How It Is Used in Real-World Production Apps
* **Don't Hardcode `replicas` with HPA:** Omit `spec.replicas` (or ignore in Argo CD) when an HPA manages replica counts so GitOps doesn't fight autoscaling!

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
