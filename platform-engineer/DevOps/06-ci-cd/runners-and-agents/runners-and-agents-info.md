# CI/CD Runners & Agents (Hosted vs Self-Hosted Ephemeral)

## Short Summary (TL;DR)
* **What it is:** The actual compute machines or containers that **execute your CI/CD pipeline jobs** (GitHub Runners, GitLab Runners, Jenkins Agents, CodeBuild).
* **How it works:** Runners register with the CI control plane, **poll/pull jobs over outbound HTTPS** (no inbound firewall holes!), execute steps inside clean environments, upload logs/artifacts, and exit.
* **Real-world production use:** Using **managed hosted runners** for zero maintenance on public/small repos, and **ephemeral self-hosted runners on K8s (ARC)** for private VPC access, GPUs, caching, or lower cost at scale.
* **Cost:** **Hosted runners:** free tiers then ~$0.006–$0.008/min Linux; **self-hosted:** EC2/EKS Spot cost (often 50–70% cheaper at high volume!).

---

## 1. Hosted vs Self-Hosted Runners
* **Hosted:** Zero patching, fresh ephemeral VM per job, higher per-minute price, no direct access to private VPC DBs/clusters.
* **Self-Hosted:** Reaches private VPC/on-prem resources, supports custom hardware/Arm64/GPU, cheaper with Spot instances—**but requires strict security isolation!**

---

## 2. How Does It Work?
1. **Security Golden Rule:** **Never run untrusted fork PRs on persistent self-hosted runners!** Always use **ephemeral single-use runners** (destroyed after every job) via **Actions Runner Controller (ARC)** or GitLab K8s Executor.
2. **Scaling to Zero:** Spin runner pods dynamically when jobs queue, scale back to `0` at night on Spot nodes.

---

## 3. How It Is Used in Real-World Production Apps
* **Hybrid Setup:** Public/standard PR checks run on GitHub-hosted runners; private EKS/Terraform deploys run on ephemeral VPC self-hosted ARC runners with short-lived IAM roles.

---

## 4. What Is the Cost?
* **GitHub Hosted:** 2,000 free private mins/mo; **Self-hosted Spot:** ~$0.001–$0.003/min equiv.
