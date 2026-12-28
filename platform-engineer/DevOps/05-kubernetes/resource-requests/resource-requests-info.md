# Kubernetes Resource Requests, Limits & QoS Classes

## Short Summary (TL;DR)
* **What it is:** Declaring how much **CPU and memory** a container **needs to schedule (`requests`)** and **cannot exceed (`limits`)**—critical for cluster stability, autoscaling, and cost efficiency.
* **How it works:** `kube-scheduler` packs Pods based strictly on **`requests`**. At runtime, exceeding **memory `limit`** triggers **`OOMKilled` (`Exit 137`)**; exceeding **CPU `limit`** triggers **throttling**.
* **Real-world production use:** Enabling accurate HPA scaling, keeping cluster utilization high with Karpenter, assigning QoS classes (`Guaranteed`, `Burstable`, `BestEffort`), and right-sizing via VPA/Kubecost.
* **Cost:** **`$0.00` (Free)** — directly drives **30–60% AWS EKS bill savings** when right-sized!

---

## 1. Requests vs Limits
* **Requests = Reservation** (guaranteed minimum used by scheduler & HPA % math).
* **Limits = Ceiling** (hard cap enforced by Linux cgroups).

---

## 2. How Does It Work?
1. **QoS Classes:**
   * **`Guaranteed`:** `request == limit` for both CPU & RAM (last evicted under node pressure — ideal for DBs/critical infra!).
   * **`Burstable`:** `request < limit` (standard for APIs).
   * **`BestEffort`:** neither set (first killed under pressure — avoid in prod!).
2. **Modern CPU Limit Tip:** Always set **memory `request == limit`** (predictable OOM prevention). Many teams omit or set generous **CPU limits** to eliminate spurious latency spikes from CFS throttling—keeping `cpu request` accurate for scheduling!

---

## 3. How It Is Used in Real-World Production Apps
* **Enforce via LimitRange / Kyverno:** Reject Pods missing `requests.cpu` and `requests.memory` in production namespaces and review actual p95 usage monthly with Prometheus/Goldilocks.

---

## 4. What Is the Cost?
* **`$0.00` (Saves major cloud compute waste)**.
