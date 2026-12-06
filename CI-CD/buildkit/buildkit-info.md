# BuildKit (Modern Daemonless / Rootless Container Builds)

## Short Summary (TL;DR)
* **What it is:** The next-generation **container image builder** behind `docker buildx build`—supports **daemonless & rootless builds inside Kubernetes Pods**, parallel multi-stage builds, mount caches, and multi-arch (`amd64`/`arm64`) images.
* **How it works:** Instead of requiring a privileged `dockerd` daemon (or insecure `docker.sock` mount), **BuildKit (`moby/buildkit:rootless`)** builds OCI images directly inside unprivileged Kubernetes agent Pods using `buildctl-daemonless.sh` and pushes straight to ECR/ACR/Artifact Registry.
* **Real-world production use:** Standard image builder in GitHub Actions (`docker/build-push-action`), Jenkins Kubernetes agents, and GitLab CI—cutting build times 3x–5x with `--mount=type=cache` and registry layer caching.
* **Cost:** **`$0.00` (100% Free & Open Source, Apache-2.0)**; reduces CI compute minutes significantly via faster cached builds.

---

## 1. What Is BuildKit?
**BuildKit** replaces the legacy single-threaded Docker builder. It executes `Dockerfile` stages in parallel, skips unused stages, mounts build secrets securely (`--mount=type=secret`, never baked into image layers!), and runs safely without `root` or `dockerd`.

---

## 2. How Does It Work?
1. **DAG Parallelism:** Independent build stages run concurrently.
2. **Cache Mounts (`--mount=type=cache`):** Persists `npm`, `pip`, or `go mod` caches across builds.
3. **Rootless in Kubernetes:** Jenkins/GitHub ARC Pods run `moby/buildkit:rootless` without privileged mode or Docker daemon access.

---

## 3. How It Is Used in Real-World Production Apps
* **Multi-Arch Graviton + x86 Builds:** `docker buildx build --platform linux/amd64,linux/arm64 --push` builds images for cheap AWS Graviton (`arm64`) EKS nodes alongside `amd64`.

---

## 4. What Is the Cost?
* **BuildKit (`buildx` / `moby/buildkit`):** **`$0.00` (Free & Open Source)**.
