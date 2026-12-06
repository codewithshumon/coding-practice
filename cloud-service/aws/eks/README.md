# AWS EKS (Elastic Kubernetes Service)

## Short Summary (TL;DR)
* **What it is:** AWS's managed Kubernetes service—AWS runs and patches the Kubernetes control plane (`kube-apiserver`, `etcd`, `kube-scheduler`, `kube-controller-manager`) across multiple Availability Zones for you.
* **How it works:** AWS manages the control plane with a 99.95% SLA; you connect worker compute via **Managed Node Groups (EC2)**, **Karpenter** (fast auto-scaling EC2), or **AWS Fargate** (serverless Pods), integrated with VPC networking, IAM (IRSA / Pod Identity), and ALB/NLB Load Balancers.
* **Real-world production use:** Standard platform for running microservices (Node, Python, Go), Ingress + TLS, Argo CD GitOps, Prometheus/Grafana observability, and background workers at scale.
* **Cost:** **`$0.10/hour` (`~$73/month`) per cluster** for the control plane, **plus** the cost of worker EC2 nodes (or Fargate vCPU/RAM), EBS volumes, NAT Gateways, and Load Balancers.

---

## 1. What Is EKS?
**Amazon Elastic Kubernetes Service (EKS)** is upstream, CNCF-conformant Kubernetes managed by AWS. Running your own Kubernetes control plane (`etcd` backups, TLS cert rotation, multi-AZ `kube-apiserver` HA, zero-downtime upgrades) is complex and risky—EKS offloads that entire control plane to AWS.

---

## 2. How Does It Work?
1. **Managed Control Plane (AWS-owned VPC):** AWS runs `kube-apiserver` and `etcd` across 3 Availability Zones automatically, handles automatic healing, and exposes a Kubernetes API endpoint.
2. **Data Plane (Your VPC):** Your Pods run on compute you choose:
   * **EKS Managed Node Groups:** AWS provisions and upgrades EC2 Auto Scaling Groups for you.
   * **Karpenter:** Modern open-source autoscaler (built by AWS) that provisions right-sized EC2 instances (including Spot) in ~45 seconds based on pending Pod requests.
   * **AWS Fargate:** Serverless Pods—no EC2 nodes to manage or patch.
3. **AWS Integrations:**
   * **VPC CNI:** Every Pod gets a real private VPC IP address.
   * **IAM Roles for Service Accounts (IRSA) / EKS Pod Identity:** Gives individual Pods least-privilege AWS IAM permissions (e.g., read S3 or Secrets Manager) without static AWS keys.
   * **AWS Load Balancer Controller:** Automatically provisions an ALB/NLB when you create a Kubernetes `Ingress` or `Service (type: LoadBalancer)`.

---

## 3. How It Is Used in Real-World Production Apps
* **Polyglot Microservices Platform:** Runs APIs (Node/Python/Go), NGINX or ALB Ingress + TLS (`cert-manager`), HPA autoscaling, PodDisruptionBudgets, and `restricted` Pod Security Standards.
* **GitOps with Argo CD:** Argo CD runs inside EKS, watching GitHub and syncing Helm charts into `dev`, `staging`, and `prod` namespaces.
* **Mixed On-Demand + Spot Workloads:** Critical stateful/core Pods run on On-Demand/Savings-Plan EC2 nodes, while stateless APIs and CI build agents (Jenkins/ARC) run on cheap Spot nodes managed by Karpenter.
* **Production Best Practices:**
  * Run worker nodes in **private subnets** (never public IPs on nodes).
  * Use **1 cluster per environment** (or strict namespace + RBAC + NetworkPolicy isolation).
  * Upgrade Kubernetes versions regularly before standard support ends (otherwise AWS charges Extended Support fees!).

---

## 4. What Is the Cost?
1. **EKS Control Plane:** **`$0.10/hour` = `~$73/month`** per cluster (regardless of whether you have 1 node or 100 nodes).
   * *Hidden cost warning:* Clusters on **Extended Support** (outdated Kubernetes versions >14 months old) cost **`$0.60/hour` (`~$438/month`)**!
2. **Worker Nodes (Biggest Cost):** Same as EC2 pricing (e.g., 3 × `m6i.large` On-Demand ≈ `~$210/mo`, or `~$70–$120/mo` with Spot/Savings Plans).
3. **Fargate (if used instead of EC2):** `~$0.04048/vCPU-hour` + `~$0.004445/GB-hour`.
4. **Networking & Add-ons:**
   * Application Load Balancer (ALB): `~$16–$25/mo` + LCU usage.
   * NAT Gateway (for private subnets to pull ECR images): `~$32/mo` per AZ + `$0.045/GB` processed.
   * CloudWatch Container Insights logs/metrics can grow quickly if verbose debug logs aren't filtered.

**Free Tier:** None for EKS control plane (`$73/month` starts immediately when created—always `terraform destroy` or delete test EKS clusters when done!).
