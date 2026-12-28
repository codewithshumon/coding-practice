# Rootless Containers (Non-Root `USER`, Rootless Daemon & Podman)

## Short Summary (TL;DR)
* **What it is:** Eliminating `root` privileges both **inside the container** (numeric non-root `USER 10001`) and **in the container daemon itself** (rootless Docker / **Podman**).
* **How it works:** Linux **user namespaces** map UID `0` inside the container to an unprivileged host UID (e.g., `100000+`), so even a container breakout cannot gain host root access.
* **Real-world production use:** Satisfying Kubernetes **Restricted Pod Security Standards**, passing security audits (SOC 2/PCI), and running CI builds safely on shared runners.
* **Cost:** **`$0.00` (Free & Open Source — Docker Rootless / Podman)**.

---

## 1. Why Rootless Matters
By default, Docker daemon runs as host `root`, and containers default to `UID 0`—meaning a misconfigured volume mount or runtime vulnerability equals full host compromise.

---

## 2. How Does It Work?
1. **Minimum Baseline in Every Dockerfile:** Create and switch to a **numeric** non-root user (`USER 10001:10001` — numeric lets K8s verify `runAsNonRoot: true` without inspecting `/etc/passwd`).
2. **Daemonless / Rootless Engines:** **Podman** (drop-in Docker CLI replacement, rootless by default, no root daemon) or **Docker Rootless Mode** (`dockerd-rootless-setuptool.sh install`).
3. **Ports & Filesystem:** Bind app to port `8080` (non-privileged `> 1024`) and drop Linux capabilities (`--cap-drop ALL --security-opt no-new-privileges`).

---

## 3. How It Is Used in Real-World Production Apps
* **Policy-Enforced:** Kyverno / OPA Gatekeeper automatically reject any pod missing `runAsNonRoot: true` or `allowPrivilegeEscalation: false`.

---

## 4. What Is the Cost?
* **`$0.00` (Free & Open Source)**.
