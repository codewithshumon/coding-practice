# Dockerfile (Instructions, `CMD` vs `ENTRYPOINT` & `.dockerignore`)

## Short Summary (TL;DR)
* **What it is:** A declarative recipe text file telling **Docker BuildKit** step by step how to assemble a reproducible OCI container image.
* **How it works:** Key instructions: `FROM` (base image), `WORKDIR`, `COPY` (prefer over `ADD`), `RUN` (build-time commands), `ENV`, `ARG` (build-time only), `EXPOSE` (docs), `USER` (non-root), `ENTRYPOINT`, and `CMD`.
* **Real-world production use:** Packaging services consistently with pinned base digests, `.dockerignore` (blocking `.git`, `.env`, `node_modules`), exec-form startup commands, and minimal attack surface.
* **Cost:** **`$0.00` (Free)**.

---

## 1. What Is a Dockerfile?
A clean Dockerfile is the foundation of fast builds, tiny images, graceful shutdowns, and strong container security.

---

## 2. How Does It Work?
1. **`CMD` vs `ENTRYPOINT`:** `ENTRYPOINT` sets the fixed executable; `CMD` sets default args (easily overridden at `docker run`). Always use **exec JSON form** (`CMD ["node", "server.js"]`) so `PID 1` receives `SIGTERM`!
2. **`COPY` vs `ADD`:** Always prefer `COPY` (explicit & predictable); `ADD` auto-extracts tarballs and fetches URLs unexpectedly.
3. **`.dockerignore`:** Exclude `.git`, `.env`, `node_modules`, `__pycache__`, and local build artifacts so builds stay fast and never leak secrets into layers.

---

## 3. How It Is Used in Real-World Production Apps
* **Lint with Hadolint:** Catch missing pins, root users, apt cache leaks, and shell-form `CMD` bugs on every PR.

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
