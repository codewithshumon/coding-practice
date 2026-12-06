# Google Kubernetes Engine (GKE)

## Short Summary (TL;DR)
* **What it is:** Google Cloud's flagship managed Kubernetes service (created by the founders of Kubernetes)—supports both **GKE Autopilot** (Google manages nodes & scaling; pay per Pod) and **GKE Standard** (you manage node pools).
* **How it works:** Runs a Regional multi-zone control plane (`kube-apiserver`, `etcd`) with native **VPC-native Alias IPs**, **Workload Identity** (Pod-to-GCP auth without JSON keys), **GKE Gateway / Ingress**, and **Cloud Logging/Monitoring + Managed Prometheus**.
* **Real-world production use:** Enterprise microservices (`node-api`, `python-api`, `go-api`), Argo CD GitOps, multi-zone auto-scaling, and GPU/AI workloads on Google's global network.
* **Cost:** **1 zonal or Autopilot cluster control plane per billing account is `$0` (free tier credit)**; additional clusters cost **`$0.10/hour` (`~$73/month`)** control-plane fee; **Autopilot** bills per Pod vCPU/RAM requested (`~$0.0445/vCPU-hr` + `~$0.0049/GB-hr`); **Standard** bills per GCE node VM.

---

## 1. What Is GKE?
**GKE** is widely considered the most mature managed Kubernetes service in the cloud, with automatic node auto-repair, auto-upgrades, Release Channels (`Rapid`, `Regular`, `Stable`), and **Autopilot** mode.

---

## 2. How Does It Work?
1. **Autopilot vs. Standard:**
   * **Autopilot (Google's default):** Google provisions/scales nodes automatically, enforces security baselines (`PodSecurity`), and bills only for requested Pod CPU/RAM.
   * **Standard:** You configure Compute Engine node pools (including **Spot VMs** up to 91% off).
2. **Workload Identity:** Links a Kubernetes `ServiceAccount` directly to a GCP IAM Service Account—zero static JSON key files!
3. **Gateway API / Ingress:** Automatically provisions Global External HTTPS Load Balancers + Google-managed SSL certs.

---

## 3. How It Is Used in Real-World Production Apps
* **Zero-Ops Kubernetes (Autopilot):** Teams deploy Helm charts via Argo CD onto GKE Autopilot without ever patching Linux nodes.
* **Production Best Practices:** Use **Private GKE Clusters** (private nodes + authorized master networks), **Workload Identity**, and **Regional** (3-zone) clusters for HA.

---

## 4. What Is the Cost?
* **Cluster Management Fee:** **$74.40/month (`$0.10/hr`)** per cluster (your **first Autopilot or Zonal cluster** receives a `$74.40/mo` free credit!).
* **GKE Autopilot Compute:** `~$0.0445/vCPU-hr` + `~$0.0049/GB-hr` (`0.5 vCPU + 1 GB` Pod ≈ `~$19/mo`; Spot Pods ~70% cheaper).
* **GKE Standard Compute:** Standard Compute Engine VM prices + Persistent Disks (`~$0.04–$0.17/GB-mo`).
