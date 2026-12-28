# Caching Dependencies in CI/CD (npm, pip, Go, Maven & Docker)

## Short Summary (TL;DR)
* **What it is:** Saving and restoring downloaded third-party packages and build caches (`node_modules`, `.cache/pip`, Go module cache, BuildKit layers) across CI runs so pipelines skip re-downloading gigabytes every commit.
* **How it works:** Cache entries are keyed by a **lockfile hash** (e.g., `hashFiles('package-lock.json')`); cache hits restore instantly, while lockfile changes trigger a fresh install and update the cache.
* **Real-world production use:** Cutting CI pipeline times by **50–80%** (`8 min → 2 min`) and lowering hosted runner bills using `actions/cache`, GitLab `cache:`, and Docker BuildKit `type=gha`/`registry`.
* **Cost:** **Included free up to vendor limits** (e.g., GitHub Actions includes **10 GB cache/repo free**).

---

## 1. Why Caching Matters
Slow CI kills developer flow and burns money. Caching immutable dependencies makes pipelines fast without sacrificing build correctness.

---

## 2. How Does It Work?
1. **Exact Key + Fallback Prefix:**
   * Key: `linux-node-${{ hashFiles('**/package-lock.json') }}`
   * Restore-keys fallback: `linux-node-` (avoids cold misses on minor lockfile edits).
2. **Docker Layer Cache:** `docker/build-push-action` with `cache-from: type=gha` and `cache-to: type=gha,mode=max` caches intermediate multi-stage builder layers!
3. **Safety Caveat:** Never cache secrets or trust caches written by untrusted fork PRs (cache poisoning risk — keep PR caches read-only from `main`).

---

## 3. How It Is Used in Real-World Production Apps
* **Biggest Win:** Combine language cache (`setup-node`/`setup-go` built-in cache) + BuildKit `mode=max` cache + `--mount=type=cache` in Dockerfiles.

---

## 4. What Is the Cost?
* **GitHub Actions Cache:** Free up to **10 GB per repo** (LRU eviction).
