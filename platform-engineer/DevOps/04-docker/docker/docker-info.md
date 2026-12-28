# Docker (Containers & Multi-Stage Production Images)

## Short Summary (TL;DR)
* **What it is:** The industry-standard platform for packaging apps and all their dependencies into lightweight, portable **OCI containers** that run identically on a developer's laptop, CI/CD, and Kubernetes.
* **How it works:** A `Dockerfile` defines build layers; **BuildKit (`docker buildx`)** builds multi-stage images (builder $\rightarrow$ minimal/distroless non-root runtime), and the container runtime (**containerd**) isolates processes using Linux **namespaces** and **cgroups** (CPU/RAM limits).
* **Real-world production use:** Packages `node-api`, `python-api`, and `go-api` with multi-stage builds, `USER <numeric-uid>` (non-root), `.dockerignore`, pinned base images, and healthchecks—run in production via **Kubernetes / ECS** (not `docker run`).
* **Cost:** **Docker Engine, containerd, and BuildKit are `$0.00` (Free & Open Source)**; **Docker Desktop** is free for personal/small business (<250 employees & <$10M revenue), and `$9–$24/user/mo` for larger enterprises.

---

## 1. What Is Docker?
**Docker** packages code + runtime + system libraries into immutable OCI images. Unlike VMs (which virtualize an entire OS kernel), containers share the host Linux kernel, starting in milliseconds and using a fraction of the RAM.

---

## 2. How Does It Work?
1. **Multi-Stage `Dockerfile`:** Stage 1 (`builder`) compiles TypeScript/Go/wheels; Stage 2 (`runtime`: `alpine` or `distroless:nonroot`) copies *only* the compiled binary/build artifacts—shrinking images by 70–90% and removing compilers/shells.
2. **Linux Kernel Isolation:** **Namespaces** isolate PIDs, network, and filesystem; **cgroups** enforce `--cpus` and `--memory` limits.
3. **Production Hardening:** Non-root numeric `USER 10001`, `--read-only` root filesystem, `no-new-privileges`, and `exec`-form `CMD ["node", "app.js"]` so `PID 1` receives `SIGTERM` cleanly.

---

## 3. How It Is Used in Real-World Production Apps
* **CI Builds $\rightarrow$ Private Registry $\rightarrow$ K8s/ECS:** BuildKit builds `sha-<commit>` images, Trivy scans them, and EKS/AKS/GKE/ECS runs them using `containerd` (Docker Engine on the host is only for local dev or `kind`).

---

## 4. What Is the Cost?
* **Docker Engine / containerd / BuildKit (Linux):** **`$0.00` (Free)**.
* **Docker Desktop (Enterprise):** `$9–$24/user/month` (or free open-source alternatives like Rancher Desktop / OrbStack / Podman).
