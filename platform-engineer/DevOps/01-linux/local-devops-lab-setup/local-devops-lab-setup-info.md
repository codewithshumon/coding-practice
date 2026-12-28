# Local DevOps Lab Setup (Docker, kind/k3s, Terraform & Tools)

## Short Summary (TL;DR)
* **What it is:** A self-contained local Linux sandbox for practicing Docker, Kubernetes, Terraform, Ansible, Prometheus/Grafana, and CI/CD safely at zero cloud cost.
* **How it works:** Install Docker Engine + Compose, a lightweight local K8s cluster (**`kind`**, **`k3d`**, or **`minikube`**), `kubectl`, `helm`, `terraform`/`tofu`, `ansible`, `jq`, and `trivy` on your laptop or home server.
* **Real-world production use:** Reproducing Helm charts, K8s NetworkPolicies, RBAC, and Terraform modules locally before touching staging or incurring AWS/GCP bills.
* **Cost:** **`$0.00` (Free — runs on your local machine)**.

---

## 1. Why Build a Local DevOps Lab?
Practicing on a local lab removes fear of surprise cloud bills, gives instant feedback loops, and mirrors real production Kubernetes and observability stacks offline.

---

## 2. How Does It Work?
1. **Container Layer:** Install Docker Engine + Compose v2 (`docker compose version`), verify non-root `docker` group access.
2. **Local Kubernetes:** Run `kind create cluster` or `k3d cluster create` to spin up multi-node K8s clusters in seconds; tear down with `delete` to free RAM.
3. **Core CLI Toolkit:** `kubectl`, `k9s`, `kubectx`/`kubens`, `helm`, `terraform`/`opentofu`, `ansible`, `jq`, `yq`, `trivy`, `git`.
4. **Full Setup Guide:** See the detailed walkthrough in [linux_devops_home_lab_setup_guide.md](../../linux_devops_home_lab_setup_guide.md).

---

## 3. How It Is Used in Real-World Production Apps
* **Pre-Flight Validation:** Platform engineers test new operators (Argo CD, cert-manager, Kyverno, Prometheus) inside ephemeral `kind` clusters in CI and locally before rolling to EKS/GKE.

---

## 4. What Is the Cost?
* **`$0.00` (Free & Open Source)**.
