# Docker Layers & Build Caching (BuildKit & Fast CI Builds)

## Short Summary (TL;DR)
* **What it is:** Docker's stacked content-addressed filesystem design where each Dockerfile instruction produces a cacheable read-only layer—dramatically speeding up rebuilds.
* **How it works:** If a layer's instruction and copied input checksums haven't changed, Docker reuses the cached layer. **Any change invalidates that layer and every layer after it.**
* **Real-world production use:** Copying dependency lockfiles (`package-lock.json`, `go.sum`, `requirements.txt`) *before* source code, using **BuildKit cache mounts** (`--mount=type=cache`), and sharing registry cache in CI.
* **Cost:** **`$0.00` (Free — built into BuildKit)**.

---

## 1. Why Layers & Caching Matter
Bad layer ordering turns a 10-second rebuild into a 5-minute full `npm install` on every single line edit—wasting developer time and CI minutes.

---

## 2. How Does It Work?
1. **Least-to-Most Frequently Changed:** `FROM` → OS packages → copy lockfiles → install deps → **copy app source code last** → build.
2. **Don't Leak Files in Earlier Layers:** Deleting a big file in a *later* `RUN rm` doesn't shrink image size—clean caches in the **same `RUN`** layer!
3. **BuildKit Mounts:** `RUN --mount=type=cache,target=/root/.npm npm ci` speeds builds without bloating image layers.
4. **Remote CI Cache:** Use `--cache-from type=gha` (GitHub Actions) or `type=registry` for ephemeral CI runners.

---

## 3. How It Is Used in Real-World Production Apps
* **Inspect Bloat:** Run **`dive <image>`** to visualize every layer's size, wasted duplicate bytes, and cache efficiency.

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
