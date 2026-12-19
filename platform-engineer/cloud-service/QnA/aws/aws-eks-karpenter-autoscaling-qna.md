# Amazon EKS Karpenter Node Autoscaling Q&A

**Services:** Amazon EKS (`v1.37`), Karpenter, EC2 Fleet API (`Spot` & `On-Demand`), Managed Node Groups, Auto Scaling Groups  
**Topic:** What Karpenter Is (Plain-English Analogy), How Direct Fleet Provisioning & Consolidation Work, `EC2NodeClass` vs. `NodePool`, Pairing `system-ng` + Karpenter in Real-World Production, and AWS Free Plan Instance-Type Constraints

---

## Q1: What is Karpenter (in plain English), and how is it different from a Managed Node Group + Cluster Autoscaler?

### Short Summary

**Karpenter** is an open-source, Kubernetes-native node autoscaler that watches **`Pending` Pods** and calls the **AWS EC2 Fleet API directly** to launch the **exact right EC2 instance (size, AZ, Spot or On-Demand)** in **~30–60 seconds** — completely bypassing EC2 Auto Scaling Groups (ASGs). Unlike **Cluster Autoscaler** (which is locked to fixed pre-configured ASGs and takes 3–5 minutes), Karpenter right-sizes compute dynamically per Pod and automatically deletes or consolidates underused nodes.

---

### Detailed Explanation

#### 1. Easy Mental Model: Fixed Van Fleet vs. Smart On-Demand Dispatcher

* **Managed Node Group + Cluster Autoscaler (old way):** Imagine buying only fixed 4-seat vans. When a group of 1 or 9 people needs a ride, the manager calls the factory to send another identical 4-seat van. Slow (**3–5 minutes**), rigid, and wastes half-empty capacity.
* **Karpenter (modern way):** Imagine a **smart Uber/taxi dispatcher**. The instant a Pod asks *"I need 2 vCPU and 4 GiB RAM, fast and cheap"*, Karpenter checks live EC2 pricing & availability across AZs and dispatches the exact cheapest matching car in **~30–60 seconds** — and sends empty cars home automatically when traffic drops.

#### 2. Karpenter vs. Cluster Autoscaler vs. Managed Node Groups

| Feature | Managed Node Group + Cluster Autoscaler | Karpenter |
|---|---|---|
| **How it launches EC2** | Updates ASG `DesiredCapacity` (indirect) | Calls EC2 `CreateFleet` **directly** |
| **Scale-up speed** | ~3–5 minutes | **~30–60 seconds** |
| **Instance sizing** | Fixed to pre-created ASG templates | Picks optimal size from **hundreds** of families automatically |
| **Spot diversification** | Manual ASG per family/size | Built-in automatic Spot → On-Demand fallback |
| **Cost shrinking** | Basic empty-node scale-in only | **Consolidation** (bin-packs & swaps big nodes for smaller/cheaper ones) |

### Common Gotchas & Interview Takeaways

* **Interview one-liner:** *"Cluster Autoscaler scales pre-defined Auto Scaling Groups; Karpenter is group-less — it provisions right-sized EC2 instances directly via the Fleet API based on exact unschedulable Pod specs and consolidates them when underutilized."*
* **Don't delete `system-ng`:** Karpenter itself runs *inside* the cluster, so you always keep a tiny static On-Demand Managed Node Group for Karpenter and core controllers!

---

## Q2: How does Karpenter actually work step by step (including Consolidation)?

### Short Summary

Karpenter follows a continuous **5-step control loop**: detect **`Pending` Pods** → compute exact combined CPU/RAM/AZ/constraint requirements → call **EC2 `CreateFleet`** directly → join & bind Pods in ~30–60s → run **Consolidation** to merge, downsize, or terminate idle/underused nodes automatically (**40–70% EC2 cost savings**).

---

### Detailed Explanation

1. **Pod goes `Pending`:** A traffic spike or CI build creates new VoiceSeek Pods that cannot fit on existing nodes.
2. **Batch & Calculate:** Karpenter groups pending Pods and reads every requirement (`requests.cpu`, `requests.memory`, `kubernetes.io/arch`, topology spread, taints/tolerations, EBS AZ pinning).
3. **Select Cheapest Valid EC2:** Using real-time AWS capacity & pricing data, Karpenter picks the optimal instance type (e.g., `c7i.large` Spot vs `m7i.xlarge` On-Demand) in the right AZ and calls **`CreateFleet`**.
4. **Fast Join & Schedule:** The AL2023 node boots, registers with EKS, and Pods immediately move `Pending → ContainerCreating → Running`.
5. **Consolidation (Scale-In & Right-Sizing):** When traffic drops or Jenkins builds finish, Karpenter detects that 2 half-empty nodes can fit onto 1 smaller/cheaper node (respecting `PodDisruptionBudget`!), drains one safely, moves Pods, and **terminates the wasted EC2 instance**.

```text
Pending Pods ──► Karpenter Controller ──► EC2 CreateFleet (30–60s) ──► Node Ready
                         ▲                                                   │
                         └──── Consolidation (drain & terminate idle) ◄──────┘
```

### Common Gotchas & Interview Takeaways

* **Always define accurate Pod `resources.requests`:** Karpenter sizes nodes purely from `requests`, **NOT** actual runtime usage. Missing or inflated `requests` cause wrong node sizes or wasted money.
* **Always set `PodDisruptionBudget` (`PDB`):** Consolidation respects PDBs so Karpenter won't evict the last healthy replica of `backend` or `frontend` during scale-in.

---

## Q3: What are the 2 core Karpenter Kubernetes objects (`EC2NodeClass` vs. `NodePool`)?

### Short Summary

Karpenter cleanly separates **infrastructure blueprint (`EC2NodeClass`)** from **scheduling & cost policy (`NodePool`)**: `EC2NodeClass` defines *how* AWS launches the EC2 machine (VPC subnets, Security Groups, IAM role, AMI, encrypted disk), while `NodePool` defines *which* machines are allowed (families, Spot/On-Demand, CPU/RAM caps, taints, and consolidation rules).

---

### Detailed Explanation

| Custom Resource (`CRD`) | Role | Key Fields You Configure |
|---|---|---|
| **`EC2NodeClass`** | **AWS Blueprint** *(infra)* | `subnetSelectorTerms` (`karpenter.sh/discovery`), `securityGroupSelectorTerms`, `role` (`KarpenterNodeRole`), `amiFamily` (`AL2023`), `blockDeviceMappings` (`gp3`, KMS encrypted), `metadataOptions` (`httpPutResponseHopLimit: 1`) |
| **`NodePool`** | **Scheduling Policy** *(rules)* | `instance-category` (`c`, `m`, `r`), `instance-family`, `capacity-type` (`spot`, `on-demand`), `kubernetes.io/arch`, `limits` (`cpu: 100`, `memory: 200Gi`), `taints`, `disruption.consolidationPolicy` (`WhenEmptyOrUnderutilized`) |

#### Why This Separation Matters in Real Teams

* Platform engineers own **1 shared `EC2NodeClass`** per cluster (enforcing encrypted disks, IMDSv2 hop=1, private subnets, least-privilege IAM).
* Application / CI teams can use **multiple `NodePool`s** pointing to that same `EC2NodeClass` — e.g., a **`general-spot` pool** for `frontend`/`backend`, a **`jenkins-agents` pool** with `WhenEmpty` (auto-terminates after builds), and a **`stateful-ondemand` pool** for latency-sensitive workloads.

### Common Gotchas & Interview Takeaways

* **Missing Subnet/SG Discovery Tags:** If private subnets aren't tagged with **`karpenter.sh/discovery=<cluster-name>`**, Karpenter fails to launch nodes with *"no subnets found"*.
* **Always set `limits` on every `NodePool`:** Prevents a runaway bug (e.g., an infinite Deployment/HPA loop) from launching hundreds of EC2 instances and draining your cloud budget!

---

## Q4: How do real-world production teams use Karpenter (and why pair it with a tiny `system-ng`)?

### Short Summary

Production EKS clusters almost always run a **hybrid compute design**: a **small On-Demand Managed Node Group (`system-ng`, 2 nodes)** for critical platform controllers that must *never* be interrupted by Spot evictions, paired with **Karpenter `NodePool`s (Spot + On-Demand fallback)** for all app Pods, CI build agents, and batch jobs.

---

### Detailed Explanation

| Compute Layer | Managed By | Capacity | What Runs Here |
|---|---|---|---|
| **System Layer (`system-ng-x86`, 2 nodes)** | EKS Managed Node Group | **On-Demand** | `CoreDNS`, `Karpenter` controller, `AWS Load Balancer Controller`, `External Secrets Operator`, `Prometheus` / `Grafana`, **`Jenkins Controller`** |
| **App Layer (`voiceseek-app` NodePool)** | **Karpenter** | **Spot** (+ On-Demand fallback) | `frontend`, `backend`, `dialer-service` *(stateless, multi-replica, PDB-protected)* |
| **CI Build Layer (`jenkins-agent` NodePool)** | **Karpenter** | **Spot** (`WhenEmpty`, `consolidateAfter: 60s`) | Ephemeral **Jenkins / Kaniko build Pods** — scales to `0` nodes when nobody is pushing code! |

#### Real-World Benefits

* **Zero circular dependency:** If Spot reclaimed the node running Karpenter itself, nothing could replace it. Keeping Karpenter on `system-ng` On-Demand solves that permanently.
* **Near-zero idle CI cost:** Dedicated EC2 Jenkins build servers cost money 24/7. With a Karpenter `jenkins-agent` `NodePool`, a fast node launches when GitHub triggers a build and terminates 60 seconds after the build completes.
* **Graceful Spot Interruption Handling:** Pairing Karpenter with an SQS Spot Interruption Queue gives Pods up to **2 minutes** warning to drain connections cleanly before AWS reclaims the Spot node.

### Common Gotchas & Interview Takeaways

* **Never run stateful databases or Jenkins Controller on Spot:** Always isolate stateful/control-plane workloads on `On-Demand` nodes with persistent EBS volumes.
* **Use `topologySpreadConstraints` across AZs:** Ensures replicas of `backend` and `frontend` spread across `us-east-2a / 2b / 2c` instead of packing onto one single AZ node.

---

## Q5: Should you skip or install Karpenter on an AWS Free Plan lab account?

### Short Summary

On an **AWS Free Plan** account where EC2 launches are restricted to only **10 Free-Tier–eligible instance types** (e.g., `t3/t4g/t8i/t9g` micro/small, `c7i-flex.large`, `m7i-flex.large`), **skipping Karpenter** (`Option A`) is simpler and avoids blocked instance launches, while installing it pinned strictly to **`c7i-flex.large` / `m7i-flex.large`** (`Option B`) is still great if you want hands-on practice configuring `EC2NodeClass` + `NodePool`.

---

### Detailed Explanation

#### 1. Why the AWS Free Plan Limits Karpenter

In our VoiceSeek EKS lab (`us-east-2`), launching **`t4g.medium`** failed in the ASG `Activity` tab with:

```text
InvalidParameterCombination - The specified instance type is not eligible for Free Tier.
```

Running `aws ec2 describe-instance-types --filters "Name=free-tier-eligible,Values=true"` showed only 10 allowed types — topped by **`c7i-flex.large` (`2 vCPU, 4 GiB, x86_64`)** and **`m7i-flex.large` (`2 vCPU, 8 GiB, x86_64`)**.

* If you leave Karpenter's `NodePool` with broad defaults (`c`, `m`, `r`), Karpenter will try to launch blocked types (like `c6i.large` or `m7a.large`) and fail with the exact same `InvalidParameterCombination` error.
* If you pin `node.kubernetes.io/instance-type` strictly to `["c7i-flex.large", "m7i-flex.large"]` and `capacity-type: ["on-demand"]` *(or test Spot availability)*, Karpenter works in the lab while still teaching you real-world CRD workflows.

#### 2. Practical Decision Guide

| Situation | Best Choice |
|---|---|
| **AWS Free Plan lab (fast path to VoiceSeek + Jenkins live)** | **Skip Karpenter** for now; use `system-ng-x86` (`c7i-flex.large`, `Min=1 / Desired=2 / Max=3`) and build Karpenter cleanly in your **Terraform Phase 3** / paid prod account |
| **Hands-on Karpenter learning inside Free Plan** | Install Karpenter pinned strictly to **`c7i-flex.large` / `m7i-flex.large`** (`limits.cpu: 8`) |
| **Real production AWS account** | **Always install Karpenter** alongside a 2-node On-Demand `system-ng` |

### Common Gotchas & Interview Takeaways

* **Always verify Free Plan eligibility early:** Check `describe-instance-types --filters "Name=free-tier-eligible,Values=true"` *and* watch **EC2 → Auto Scaling Groups → `Activity`** whenever an EKS node group stays `CREATING` for >5 minutes with 0 instances.
* **Match AMI architecture to instance type:** `c7i-flex.large` and `m7i-flex.large` are **`x86_64` (`amd64`)**, so use **`AL2023_x86_64_STANDARD`** — never `AL2023_ARM_64_STANDARD`!
