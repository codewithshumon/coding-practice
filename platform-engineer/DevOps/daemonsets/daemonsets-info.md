# Kubernetes DaemonSets (One Pod per Node)

## Short Summary (TL;DR)
* **What it is:** A Kubernetes controller ensuring **exactly one copy of a Pod runs on every (or label-selected) cluster node**—automatically adding it to new nodes and cleaning up on removal.
* **How it works:** Watches cluster nodes and bypasses normal multi-replica scheduling; supports `tolerations` so agents still run on tainted control-plane or GPU nodes.
* **Real-world production use:** Cluster-wide infrastructure agents—log shippers (**Fluent Bit / Alloy**), metrics (**`node_exporter`**), CNIs (**Cilium / AWS VPC CNI**), CSI drivers, and security monitors (**Falco**).
* **Cost:** **`$0.00` (Free — core K8s object)**.

---

## 1. What Is a DaemonSet?
Whenever a workload must sit directly on *every* machine in the cluster to observe, secure, or wire networking, you use a DaemonSet—never a Deployment.

---

## 2. How Does It Work?
1. **Auto-Scaling Friendly:** When Karpenter or Cluster Autoscaler spins up a new node, DaemonSets schedule immediately before regular app Pods rely on networking/logging.
2. **Node Selection & Tolerations:** Target specific pools with `nodeSelector` (e.g., NVIDIA GPU driver DaemonSet only on GPU nodes).
3. **Watch Overhead:** Remember *every* DaemonSet consumes CPU/RAM on *every* node—keep requests lean so small nodes don't lose excessive allocatable capacity!

---

## 3. How It Is Used in Real-World Production Apps
* **Standard Stack:** `kube-proxy`/Cilium, `node_exporter`, Fluent Bit/OTel Collector, EBS CSI node driver, and Falco all run as DaemonSets.

---

## 4. What Is the Cost?
* **`$0.00` (Free — watch per-node memory/CPU tax)**.
