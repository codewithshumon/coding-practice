# Docker Image Tagging (Immutable SHAs, SemVer & Digests)

## Short Summary (TL;DR)
* **What it is:** The naming convention used to uniquely identify built container images (`repo:tag` or cryptographic `repo@sha256:...`).
* **How it works:** Tags are mutable pointers (e.g., `:latest` moves on every push!), while **content digests (`@sha256:`)** and **Git commit SHA tags (`:sha-a1b2c3d`)** uniquely freeze the exact bytes forever.
* **Real-world production use:** **Banning `:latest` in production**, deploying explicit Git SHA or SemVer tags (`:v2.3.1`), and pinning base images in Dockerfiles by major/minor version + digest.
* **Cost:** **`$0.00` (Free — tagging discipline)**.

---

## 1. Why Never Use `:latest` in Production?
With `:latest`, you cannot tell which version is running on a pod, rollbacks are impossible, caching breaks, and two nodes can silently pull *different* images during an autoscale event!

---

## 2. How Does It Work?
1. **Recommended Multi-Tag Strategy on Release:**
   * `:sha-<short-git-sha>` (every merge — traceable back to exact commit!)
   * `:v1.4.2` (semver release tag — immutable)
   * Optional `:v1.4` (convenience moving tag for non-prod/libraries only)
2. **Maximum Reproducibility:** Reference images in K8s/Dockerfiles with digests: `nginx:1.27-alpine@sha256:...` (updated automatically by **Renovate/Dependabot**).

---

## 3. How It Is Used in Real-World Production Apps
* **GitOps Friendly:** CI pushes `:sha-9f8e7d6` and updates the GitOps repo (Argo CD) with that exact tag—making `git revert` an instant, guaranteed rollback.

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
