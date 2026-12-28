# Kubernetes Autoscaling — HPA (Horizontal Pod Autoscaler)

## Short Summary (TL;DR)
* **What it is:** A built-in Kubernetes controller that automatically **scales the number of Pod replicas up or down** inside a Deployment/StatefulSet based on CPU, memory, or custom metrics.
* **How it works:** Polls **`metrics-server`** (or Prometheus Adapter/KEDA for custom RPS/queue metrics) and calculates `desiredReplicas = ceil[currentReplicas * (currentMetric / targetMetric)]`.
* **Real-world production use:** Absorbing daytime traffic surges smoothly, cutting idle overnight pods, and pairing with **Karpenter / Cluster Autoscaler** (nodes) + **KEDA** (event queues).
* **Cost:** **`$0.00` (Free — built into K8s + `metrics-server`)**.

---

## 1. How HPA Fits the 3 Autoscalers
* **HPA:** Scales **Pod count** horizontally (CPU/RAM/custom metrics).
* **VPA:** Right-sizes **Pod CPU/RAM requests** vertically.
* **Karpenter / Cluster Autoscaler:** Scales **EC2/VM Nodes** when Pods stay `Pending`.

---

## 2. How Does It Work?
1. **Prerequisite:** Target Pods **MUST define `resources.requests.cpu`** (percentage is calculated against `request`, not `limit`!).
2. **Prevent Flapping:** Configure `behavior.scaleDown.stabilizationWindowSeconds: 300` so temporary traffic dips don't thrash Pods, while `scaleUp` reacts fast (0–30s).
3. **GitOps Rule:** Remove hardcoded `replicas:` from the Deployment manifest (or ignore field in Argo CD) so GitOps doesn't reset HPA scaling!

---

## 3. How It Is Used in Real-World Production Apps
* **Best Signals:** Scale web APIs on **CPU (60–70%) or HTTP RPS**; scale background workers on **queue depth via KEDA**.

---

## 4. What Is the Cost?
* **`$0.00` (Free — saves idle compute costs)**.
