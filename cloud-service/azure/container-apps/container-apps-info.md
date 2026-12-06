# Azure Container Apps (ACA)

## Short Summary (TL;DR)
* **What it is:** Azure's serverless, Kubernetes-powered **managed container platform** (the Azure equivalent of **AWS ECS Fargate** / **GCP Cloud Run**)—runs microservices with built-in Envoy Ingress, HTTPS, Dapr, and **KEDA scale-to-zero**.
* **How it works:** Runs on top of a hidden Azure-managed Kubernetes cluster; you deploy container images from ACR with CPU/RAM, HTTP or queue-based KEDA scaling rules (`0` to `30` replicas), and traffic splitting (Blue/Green revisions).
* **Real-world production use:** Ideal for microservices (`node-api`, `python-api`, `go-api`), background Service Bus workers, and event-driven APIs when a team wants containers + KEDA + Dapr **without managing AKS nodes or Helm**.
* **Cost:** **Pay-per-second for active vCPU/RAM** (`$0` when scaled to zero on Consumption plan!), with a permanent **Always-Free grant of 180,000 vCPU-seconds + 360,000 GiB-seconds + 2 million requests/month**.

---

## 1. What Is Azure Container Apps?
**Azure Container Apps (ACA)** gives you Kubernetes + Envoy + KEDA + Dapr as a fully managed PaaS—you never see `kubectl` or patch worker nodes.

---

## 2. How Does It Work?
1. **Container Apps Environment:** Isolated VNet-integrated boundary sharing a Log Analytics workspace.
2. **Revisions & Traffic Splitting:** Every deploy creates an immutable Revision; shift `10%` traffic to `rev-2` for Canary testing, then `100%`.
3. **KEDA Autoscaling:** Scales from `0` $\rightarrow$ `N` based on HTTP requests, CPU/RAM, or Azure Service Bus / Kafka queue depth.

---

## 3. How It Is Used in Real-World Production Apps
* **Fast-Moving Microservices:** Deploy `node-api`, `python-api`, `go-api` inside a private VNet behind **Azure Front Door** or **Application Gateway**.
* **Scale-to-Zero Dev/Staging:** `dev` environments scale to `0` replicas overnight and cost `$0`.

---

## 4. What Is the Cost?
* **Always-Free Monthly Grant:** First **180,000 vCPU-s**, **360,000 GiB-s**, and **2M HTTP requests/month** are **free**.
* **Consumption Plan (after free grant):** `~$0.000024/vCPU-second` + `~$0.000003/GiB-second` (`0.5 vCPU + 1 GiB` running 24/7 ≈ `~$38/mo`; idle/scaled-to-zero = `$0`).
* **Dedicated Workload Profiles:** Fixed per-node pricing for heavy 24/7 or GPU workloads.
