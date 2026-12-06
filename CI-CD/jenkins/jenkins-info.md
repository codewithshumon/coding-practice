# Jenkins (CI Automation Server + Kubernetes Agents)

## Short Summary (TL;DR)
* **What it is:** The most widely deployed open-source **CI/CD automation server**, driven by **Pipeline-as-Code (`Jenkinsfile`)** and thousands of plugins.
* **How it works:** In modern production, the **Jenkins Controller** runs inside **Kubernetes** (configured via **JCasC**), and for every build it dynamically launches an ephemeral **Kubernetes Agent Pod** (with `helm`, rootless `buildkit`, and `trivy`) over port `50000`, then deletes the Pod when finished.
* **Real-world production use:** Complex enterprise pipelines, hybrid on-prem/cloud builds, multi-repo orchestration, and legacy systems where GitHub Actions/GitLab CI aren't used.
* **Cost:** **`$0.00` software license (MIT/Open Source)**; you pay only for the Kubernetes/VM compute running the controller and ephemeral build Pods.

---

## 1. What Is Jenkins?
**Jenkins** is a self-hosted, infinitely extensible CI/CD orchestrator. Modern Jenkins avoids brittle "click-ops" UI jobs by storing declarative **`Jenkinsfile`** pipelines in Git.

---

## 2. How Does It Work?
1. **Declarative `Jenkinsfile`:** `pipeline { agent { kubernetes { ... } } stages { ... } }` checked into the repo root.
2. **Kubernetes Plugin (Ephemeral Agents):** Jenkins talks to `kube-apiserver` using RBAC (`pods`, `pods/exec`, `pods/log`), spins up a multi-container agent Pod (`buildkit:rootless` + `trivy` + `helm`), runs the build, and terminates the Pod immediately.
3. **JCasC (Jenkins Configuration as Code):** Stores all plugins, clouds, and RBAC in YAML so Jenkins can be rebuilt reproducibly.

---

## 3. How It Is Used in Real-World Production Apps
* **Daemonless/Rootless Builds in K8s:** Never mount `/var/run/docker.sock` into Jenkins agents (huge security risk!); use **rootless BuildKit (`buildctl-daemonless.sh`)** inside Kubernetes Pods.

---

## 4. What Is the Cost?
* **Jenkins Software:** **`$0.00` (100% Free & Open Source)**.
* **Infrastructure:** Typically 1 controller (`~$30–$70/mo` on K8s/EC2) + Spot Kubernetes agent Pods that scale to 0 when idle.
