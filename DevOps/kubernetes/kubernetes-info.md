# Kubernetes (K8s Container Orchestration)

## Short Summary (TL;DR)
* **What it is:** The CNCF open-source **container orchestration platform** that automates scheduling, self-healing, zero-downtime rollouts, service discovery, and autoscaling of containerized applications across clusters of nodes.
* **How it works:** A **Control Plane** (`kube-apiserver`, `etcd`, `kube-scheduler`, `kube-controller-manager`) continuously reconciles desired YAML state against **Worker Nodes** (`kubelet`, `kube-proxy`, `containerd` + CNI) running your Pods.
* **Real-world production use:** Runs polyglot microservices (`Deployment`, `Service`, `Ingress`, `HPA`, `PDB`, `NetworkPolicy`, `RBAC`, `PodSecurity: restricted`) on **EKS**, **AKS**, **GKE**, or locally via **`kind`**.
* **Cost:** **Kubernetes software is `$0.00` (Open Source)**; managed cloud control planes cost **`$0.10/hour` (`~$73/month`)** on EKS/AKS Standard (1st GKE Autopilot cluster free) + worker node compute.

---

## 1. What Is Kubernetes?
**Kubernetes** turns a pool of servers into one unified platform. Instead of manually SSHing into servers to restart crashed containers or update NGINX configs, you declare your desired state in YAML and Kubernetes maintains it 24/7.

---

## 2. How Does It Work?
1. **Workloads:** `Deployment` manages stateless `ReplicaSet`s & `RollingUpdate` (`maxUnavailable: 0`, `maxSurge: 1`); `StatefulSet` manages stateful DBs/queues; `DaemonSet` runs 1 Pod per node (logging/CNI).
2. **Networking & Edge:** `Service` (`ClusterIP`) gives Pods stable internal DNS + load balancing; `Ingress` / `Gateway` exposes HTTPS externally; `NetworkPolicy` acts as a Pod firewall.
3. **Resilience & Security:** `readinessProbe` + `livenessProbe`, `PodDisruptionBudget` (`minAvailable: 1`) for safe node drains, `HPA` for auto-scaling, `RBAC`, and `Pod Security Standards (restricted)`.

---

## 3. How It Is Used in Real-World Production Apps
* **Managed K8s + GitOps:** Platform teams provision EKS/AKS/GKE with Terraform, package apps with Helm, and let Argo CD continuously sync changes from GitHub.

---

## 4. What Is the Cost?
* **Upstream K8s / `kind` / `k3s`:** **`$0.00` (Free)**.
* **Cloud Managed Control Plane:** `~$73/month` per cluster (EKS / AKS Standard) + EC2/VM worker nodes.
