# Ansible (Configuration Management & Automation)

## Short Summary (TL;DR)
* **What it is:** Red Hat's agentless **configuration management and IT automation** tool—configures Linux servers, installs OS packages, hardens SSH/firewalls, and deploys baseline services using YAML **Playbooks**.
* **How it works:** Connects from a control node to target VMs over **SSH** (or **AWS SSM Session Manager**) using an **Inventory** (static or dynamic AWS/GCP inventory) and runs **idempotent** tasks (`apt`, `copy`, `systemd`, `template`) without installing any agent on target servers.
* **Real-world production use:** Hardens Ubuntu/Debian/RHEL VMs (CIS benchmarks, UFW, fail2ban), configures self-hosted CI runners / bare-metal Kubernetes (`k3s`/`kubeadm`), and builds immutable golden AMIs alongside **Packer**.
* **Cost:** **`$0.00` (100% Free & Open Source, GPLv3)**; Red Hat Ansible Automation Platform (enterprise UI/RBAC) is paid per managed node.

---

## 1. What Is Ansible?
While Terraform *provisions* cloud resources (VPC, EC2, RDS), **Ansible** *configures* what runs inside the operating system (users, SSH hardening, systemd services, OS packages).

---

## 2. How Does It Work?
1. **Agentless:** Only Python + SSH needed on target Linux hosts.
2. **Idempotent Modules:** Running the same Playbook 10 times produces the exact same state (`changed=0` on repeat runs).
3. **Roles & Ansible Vault:** Group reusable tasks into **Roles** and encrypt secrets with **Ansible Vault**.

---

## 3. How It Is Used in Real-World Production Apps
* **Golden VM Images & Bare-Metal:** Packer + Ansible bakes hardened AMIs so Auto Scaling Groups boot in seconds; Terraform + Ansible configures bare-metal servers or self-hosted runners.

---

## 4. What Is the Cost?
* **Ansible CLI / Community:** **`$0.00` (Free)**.
