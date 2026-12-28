# Ansible Inventory (Static, Dynamic Cloud & `group_vars`)

## Short Summary (TL;DR)
* **What it is:** The registry telling Ansible **which target hosts exist, how to group them (`web`, `db`, `prod`), and what variables belong to each host or group**.
* **How it works:** **Static inventories** list hosts in INI/YAML files (`inventory/prod/hosts.yml`); **dynamic inventories** query AWS EC2/GCP/Azure APIs live by tags (e.g., `aws_ec2` plugin) so auto-scaled hosts are always current!
* **Real-world production use:** Keeping `group_vars/` and `host_vars/` cleanly split per environment (`prod` vs `staging`), targeting EC2 fleets dynamically over **SSM** (zero SSH keys!).
* **Cost:** **`$0.00` (Free & Open Source)**.

---

## 1. Static vs Dynamic Inventory
Hardcoding IP addresses in static files breaks immediately in cloud Auto Scaling environments where instances come and go hourly—use **dynamic cloud inventory plugins** (`amazon.aws.aws_ec2`)!

---

## 2. How Does It Work?
1. **Clean Structure:**
   * `inventories/prod/hosts.yml` (or `aws_ec2.yml` dynamic plugin grouping by `tag:Role`)
   * `inventories/prod/group_vars/all.yml`, `group_vars/web.yml`
   * Encrypt sensitive vars with **`ansible-vault`** (never plaintext!)
2. **Verify Graph & Vars:** `ansible-inventory -i inventories/prod --graph --vars` confirms exact targeting *before* running a playbook!

---

## 3. How It Is Used in Real-World Production Apps
* **Zero-SSH Dynamic AWS:** Combine `amazon.aws.aws_ec2` inventory plugin with `ansible_connection: amazon.aws.aws_ssm` to configure private EC2s without port 22 or bastions.

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
