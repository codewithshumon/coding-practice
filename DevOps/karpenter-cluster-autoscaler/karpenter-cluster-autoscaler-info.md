# Karpenter & Cluster Autoscaler (Kubernetes Node Autoscaling)

## Short Summary (TL;DR)
* **What they are:** Kubernetes **node-level autoscalers**—while HPA/KEDA scale *Pods*, **Karpenter** (modern AWS/Azure standard) and **Cluster Autoscaler** provision and terminate actual **EC2/VM worker nodes** when Pods are `Pending`.
* **How they work:** When a Pod can't fit on existing nodes (`Unschedulable`), **Karpenter** inspects the Pod's exact CPU/RAM/GPU/architecture requirements and launches a right-sized **Spot or On-Demand EC2 node** in ~45 seconds (no pre-configured Auto Scaling Groups needed!) and **consolidates/terminates** underutilized nodes automatically.
* **Real-world production use:** Cuts EKS compute bills by **40%–70%** via automatic Spot fallback + node bin-packing, and eliminates manual node-group capacity guesswork during traffic spikes or CI bursts.
* **Cost:** **Karpenter & Cluster Autoscaler are `$0.00` (Free & Open Source, Apache-2.0)**; significantly **reduces** your EC2/VM bill through automated consolidation and Spot diversification.

---

## 1. Karpenter vs. Cluster Autoscaler
* **Cluster Autoscaler:** Works across AWS, Azure, and GCP by scaling fixed pre-created Node Groups / ASGs (slower ~3–5 min, rigid instance sizes).
* **Karpenter (CNCF / AWS & Azure AKS NAP):** Group-less, launches the exact optimal VM size (`c6i.large`, `m6g.xlarge` ARM64, Spot) in ~45s and actively replaces big half-empty nodes with smaller ones (**Consolidation**).

---

## 2. How Does It Work?
1. **`NodePool` & `EC2NodeClass`:** Define allowed instance families, `capacity-type: ["spot", "on-demand"]`, `consolidationPolicy: WhenEmptyOrUnderutilized`, and `disruption` budgets.
2. **Graceful Drain:** Respects `PodDisruptionBudget` (`minAvailable: 1`) and handles AWS **2-minute Spot interruption warnings** automatically.

---

## 3. How It Is Used in Real-World Production Apps
* **Senior/Staff EKS Standard:** Core system/stateful Pods run on a small `On-Demand` pool; all stateless APIs (`node-api`, `python-api`, `go-api`) and CI jobs run on Karpenter `Spot` nodes with multi-AZ consolidation.

---

## 4. What Is the Cost?
* **Karpenter / Cluster Autoscaler:** **`$0.00` (Free & Open Source)**.
