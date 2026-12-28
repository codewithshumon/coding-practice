# Docker Best Practices (Production Hardening Checklist)

## Short Summary (TL;DR)
* **What it is:** The golden checklist combining speed, reproducibility, small footprint, graceful shutdowns, and zero-trust security for production Docker images and containers.
* **How it works:** Apply 10 proven habits: multi-stage builds, minimal/distroless bases, pinned tags/digests, `.dockerignore`, layer-cache ordering, numeric non-root `USER`, exec-form `CMD`, read-only FS, dropped caps, and Trivy scanning.
* **Real-world production use:** Enforced via PR templates, **Hadolint**, **Trivy**, and **Kyverno** across every microservice repository.
* **Cost:** **`$0.00` (Free)**.

---

## 1. Production Docker Checklist
Following these rules once in a reusable template prevents 90% of container CVEs, slow builds, and deployment crashes.

---

## 2. The 10 Essentials
1. **Multi-stage builds** → strip compilers/devDeps from runtime image.
2. **Minimal bases** (`distroless`/`-slim`/`alpine`) pinned by version/digest.
3. **`.dockerignore`** → keep `.git`, `.env`, and secrets out of context.
4. **Layer ordering** → copy lockfiles and install deps *before* app code.
5. **Never bake secrets** into `ARG`/`ENV` — use `--mount=type=secret` or runtime injection.
6. **Non-root numeric `USER 10001`** + `--cap-drop ALL` + `no-new-privileges`.
7. **Read-only root filesystem** (`--read-only`, mount `/tmp` as `tmpfs`).
8. **Exec-form `CMD ["app"]`** so `SIGTERM` triggers clean graceful shutdown.
9. **Immutable image tags** (`sha-<commit>` / `vX.Y.Z`) — **never `:latest`**.
10. **Scan & lint in CI** (`hadolint` + `trivy image`) + rotate container logs.

---

## 3. How It Is Used in Real-World Production Apps
* **Golden Base Images:** Platform teams maintain vetted golden Dockerfiles so product teams inherit security and caching automatically.

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
