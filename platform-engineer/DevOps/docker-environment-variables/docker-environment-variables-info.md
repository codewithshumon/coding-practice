# Docker Environment Variables (`ENV`, `ARG`, `-e` & `env_file`)

## Short Summary (TL;DR)
* **What it is:** Passing build-time arguments (**`ARG`**) and runtime configuration (**`ENV` / `-e` / `--env-file`**) into Docker images and containers cleanly.
* **How it works:** `ARG` exists **only during `docker build`** (not in the running container); `ENV` persists into image metadata and runtime processes; `-e` / `--env-file` inject values at `docker run` time.
* **Real-world production use:** Pinning build versions with `ARG`, toggling `NODE_ENV=production` or `LOG_LEVEL=info` at runtime, and keeping **secrets out of `ENV`/`ARG` build layers** (use BuildKit `--mount=type=secret` instead!).
* **Cost:** **`$0.00` (Free)**.

---

## 1. `ARG` vs `ENV` vs Runtime `-e`
Every `ARG` and `ENV` baked during `docker build` can be inspected via `docker history` or `docker inspect`—never bake secrets or API keys into an image!

---

## 2. How Does It Work?
1. **Build-Time Secrets Safely:**
   `RUN --mount=type=secret,id=npmrc,target=/root/.npmrc npm ci` (secret is **never** saved in any image layer!).
2. **Runtime Precedence:** `docker run -e KEY=val` overrides `--env-file`, which overrides Dockerfile `ENV` defaults.
3. **Compose Interpolation:** `${PORT:-3000}` substitutes variables from `.env` or shell environment into `compose.yaml`.

---

## 3. How It Is Used in Real-World Production Apps
* **One Image for All Envs:** Never build `api:prod` and `api:staging` separately—inject environment-specific config at runtime via ECS/K8s/Secrets Manager.

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
