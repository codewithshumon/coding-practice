# Jenkins (Self-Hosted Automation & CI/CD Server)

## Short Summary (TL;DR)
* **What it is:** The veteran open-source **self-hosted CI/CD automation server** extensible via 1,800+ plugins, widely used in enterprise and legacy environments.
* **How it works:** A **Jenkins Controller** schedules builds defined in a **`Jenkinsfile`** (Declarative or Scripted Groovy Pipeline) onto **Jenkins Agents** (static VMs or ephemeral Docker/Kubernetes pods).
* **Real-world production use:** Complex enterprise builds, on-prem CI/CD, custom hardware/embedded pipelines, and multi-branch pipelines with Shared Libraries.
* **Cost:** **`$0.00` (Free & Open Source)** — you only pay for controller/agent infrastructure and maintenance.

---

## 1. What Is Jenkins?
Jenkins offers unmatched flexibility and full on-premise control, making it common in enterprises with strict compliance, private networks, or existing Groovy pipeline ecosystems.

---

## 2. How Does It Work?
1. **Controller & Agents:** Never run heavy builds on the controller—delegate jobs to isolated **agents** (ideally ephemeral K8s pods via the Kubernetes plugin).
2. **`Jenkinsfile`:** Define `pipeline { agent any; stages { ... } }` as code in Git using `post { always / success / failure }` for cleanup and notifications.
3. **Shared Libraries & Credentials:** Share common Groovy steps across repos and manage secrets safely via the **Credentials Binding** plugin.
4. **Maintenance & Security:** Keep plugins updated, use JCasC (Jenkins Configuration as Code), enable RBAC, and back up `JENKINS_HOME`.

---

## 3. How It Is Used in Real-World Production Apps
* **Hybrid & Enterprise CI:** Runs behind corporate VPNs with JCasC and ephemeral Kubernetes build agents to avoid configuration drift and snowflake build servers.

---

## 4. What Is the Cost?
* **Software:** **`$0.00` (Free & Open Source)**.
* **Operations:** Cost of controller/agent compute + engineering time for upgrades/plugin patching.
