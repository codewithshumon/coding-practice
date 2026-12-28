# Ansible Playbooks (Tasks, Plays, Handlers & YAML Automation)

## Short Summary (TL;DR)
* **What it is:** Declarative YAML automation blueprints (**`site.yml`**, **`deploy.yml`**) telling Ansible which configuration tasks to run against which inventory host groups—agentlessly over SSH/WinRM.
* **How it works:** A playbook contains one or more **plays** (`hosts`, `become: true`, `vars`, `roles`, `tasks`, `handlers`). **Handlers** run once at the end *only* when notified by a changed task (e.g., reload NGINX).
* **Real-world production use:** Configuring baseline Linux servers, patching OS fleets, hardening SSH/firewalls, deploying config templates (`template:`), and building Packer Golden AMIs.
* **Cost:** **`$0.00` (Free & Open Source)**.

---

## 1. What Makes a Good Playbook?
Use native **Ansible modules** (`apt`, `copy`, `template`, `systemd`, `user`, `lineinfile`)—avoid falling back to raw `shell`/`command` unless no module exists (and always guard `creates:`/`changed_when:`)!

---

## 2. How Does It Work?
1. **Safe Execution Flags:**
   * `ansible-playbook site.yml --syntax-check`
   * `ansible-playbook site.yml --check --diff` (**dry-run preview!**)
   * `ansible-playbook site.yml --limit web --tags nginx` (target slice)
2. **Handlers & Templates:** Render Jinja2 `.j2` templates → `notify: Reload nginx` restarts/reloads cleanly *only* when the rendered file actually changed.
3. **Linting:** Run **`ansible-lint`** on every PR.

---

## 3. How It Is Used in Real-World Production Apps
* **Packer + Ansible Combo:** Run playbooks *during* Packer AMI builds so every auto-scaled EC2 boots pre-configured in seconds.

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
