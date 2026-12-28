# Idempotency in Infrastructure as Code (Declarative Convergence)

## Short Summary (TL;DR)
* **What it is:** The defining guarantee of modern IaC (Terraform, Ansible, Crossplane, Kubernetes, CloudFormation)—**applying the same config repeatedly converges to the exact same desired state with zero unwanted changes**.
* **How it works:** Declarative engines inspect live state first, compute a minimal diff, skip already-matching resources (`0 changed` / `No changes. Your infrastructure matches`), and mutate *only* what drifted.
* **Real-world production use:** Running CI/CD pipelines confidently on every commit, auto-reconciling drift with Argo CD/Crossplane, and safely retrying failed applies without creating duplicates.
* **Cost:** **`$0.00` (Free — core IaC property)**.

---

## 1. Declarative vs Imperative Scripts
* **Imperative ("HOW"):** `aws ec2 run-instances` run twice creates **2 servers** (not idempotent!).
* **Declarative ("WHAT"):** `resource "aws_instance" "web"` run twice maintains **1 server** (idempotent!).

---

## 2. How Does It Work?
1. **Ansible Second-Run Test:** A properly written playbook reports **`changed=0`** on its second consecutive run! Watch out for raw `shell`/`command` tasks that always report `changed`—add `creates:`/`changed_when: false`.
2. **Terraform Trap:** `null_resource`/`local-exec` provisioners break idempotency and hide side effects outside state—avoid them in favor of native resources/cloud-init.
3. **Convergence Loops:** Kubernetes controllers & Argo CD re-check continuously (`reconciliation loop`), self-healing drift automatically.

---

## 3. How It Is Used in Real-World Production Apps
* **PR Proof:** Automated tests run Molecule (Ansible) or `terraform plan` twice to verify zero phantom changes after apply.

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
