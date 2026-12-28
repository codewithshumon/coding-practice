# Ansible Roles (Reusable, Modular Directory Structure)

## Short Summary (TL;DR)
* **What it is:** Ansible's standard folder layout for bundling related tasks, handlers, Jinja2 templates, files, defaults, and variables into **reusable, shareable units** (e.g., `roles/nginx`, `roles/node_exporter`).
* **How it works:** Playbooks invoke roles cleanly (`roles: [common, docker, nginx]`) instead of maintaining giant 1,000-line single YAML files; community roles install via **Ansible Galaxy Collections**.
* **Real-world production use:** Sharing standardized OS hardening, firewall, monitoring-agent, and runtime roles across dozens of server groups and projects.
* **Cost:** **`$0.00` (Free & Open Source)**.

---

## 1. Standard Role Layout
```text
roles/nginx/
├── defaults/main.yml   # safe lowest-precedence defaults (override freely!)
├── vars/main.yml       # higher-precedence internal role constants
├── tasks/main.yml      # main steps (split into install.yml, config.yml)
├── handlers/main.yml   # reload/restart handlers
├── templates/          # *.j2 Jinja2 templates
├── files/              # static files
└── meta/main.yml       # metadata & dependencies
```

---

## 2. How Does It Work?
1. **`defaults/` vs `vars/`:** Put user-overridable knobs in `defaults/main.yml` (lowest precedence) so inventories/playbooks can override them effortlessly.
2. **Reuse Collections:** Pin external collections (`community.general`, `amazon.aws`, `ansible.posix`) in `requirements.yml` and install with `ansible-galaxy install -r requirements.yml`.
3. **Scaffold Quickly:** `ansible-galaxy role init roles/myapp` creates the skeleton in 1 second.

---

## 3. How It Is Used in Real-World Production Apps
* **Composable Fleets:** Every host group layers clean roles (`common` → `security` → `monitoring` → `app_role`).

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
