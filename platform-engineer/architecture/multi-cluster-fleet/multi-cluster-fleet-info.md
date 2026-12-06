# Multi-Cluster & Multi-Region Kubernetes Fleet Management

## Short Summary (TL;DR)
* **What it is:** Staff-level architecture for operating **multiple Kubernetes clusters** across environments (`nonprod`, `prod`) and regions (`us-east-1`, `eu-west-1`) reliably—using **Hub-and-Spoke GitOps**, **Blue/Green cluster upgrades**, and **Cluster API (CAPI) / Terraform**.
* **How it works:** A central **Management/Hub cluster** runs **Argo CD** with **`ApplicationSet`** (Matrix/Cluster/Git generators) to push standardized platform add-ons (`ingress-nginx`, `cert-manager`, `external-secrets`, `kyverno`, `prometheus`) and app releases across 5–50 remote spoke clusters automatically.
* **Real-world production use:** Isolates `prod` blast radius across regions, meets EU/US data residency laws (GDPR), and lets Platform teams perform **zero-risk Kubernetes version upgrades** by spinning up a new cluster (`1.32`), shifting Route 53/Global LB weight `10%` $\rightarrow$ `100%`, and deleting the old cluster (`1.31`).
* **Cost:** Adds `$73/month` control-plane fee per additional EKS/AKS cluster, **but** prevents catastrophic single-cluster outages and expensive AWS Extended Support fees (`$438/mo`)!

---

## 1. Key Patterns in Fleet Management
1. **Hub-and-Spoke Argo CD (`ApplicationSet`):** Add a cluster Secret labeled `env: prod` $\rightarrow$ Argo CD automatically installs the entire observability, security, and app stack onto it.
2. **Ephemeral / Blue-Green Cluster Upgrades:** Instead of risky in-place control-plane/CNI upgrades on 1 giant cluster, provision a fresh cluster via Terraform, test, shift DNS/LB traffic, and decommission the old cluster cleanly.

---

## 2. What Is the Cost?
* **Argo CD `ApplicationSet` / Cluster API:** **`$0.00` (Open Source)** + `$73/mo` per cloud K8s control plane.
