# Kubernetes ConfigMaps (Non-Secret Runtime Configuration)

## Short Summary (TL;DR)
* **What it is:** A Kubernetes object storing **non-sensitive key-value pairs and config files** decoupled from container images so one image runs across `dev`, `staging`, and `prod`.
* **How it works:** Inject into Pods either as **environment variables** (`envFrom` / `valueFrom`) or as **mounted files** (`volumes:` — auto-updated when edited, though apps may need reload).
* **Real-world production use:** Feature flags, API URLs, log levels, `nginx.conf`, Prometheus scrape configs, and tuning flags—**never store passwords or keys here!**
* **Cost:** **`$0.00` (Free — core K8s object, 1 MiB max size)**.

---

## 1. What Is a ConfigMap?
ConfigMaps implement 12-Factor config separation inside Kubernetes: change a URL or config file without rebuilding your Docker image.

---

## 2. How Does It Work?
1. **Env Vars vs Mounted Files:** Env var changes **require Pod restart** to take effect; mounted files refresh asynchronously (~60s) unless using `subPath` (never auto-updates!).
2. **Auto-Rollout on Change:** Use **Kustomize `configMapGenerator`** (appends content hash to name!) or **Stakater Reloader** so Deployments restart cleanly whenever a ConfigMap changes.
3. **Size Limit:** Max 1 MiB (stored in `etcd`).

---

## 3. How It Is Used in Real-World Production Apps
* **GitOps Safe:** Commit ConfigMaps straight to Git (since they contain zero secrets) and generate per-env overrides via Kustomize/Helm.

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
