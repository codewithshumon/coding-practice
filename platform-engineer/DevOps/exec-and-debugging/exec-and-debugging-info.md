# Docker `exec` & Debugging (`exec`, `inspect`, `events` & Ephemeral Tools)

## Short Summary (TL;DR)
* **What it is:** The practical toolkit for entering live containers, checking why a container exited immediately, inspecting mounts/env/networks, and debugging minimal distroless images.
* **How it works:** Use **`docker exec -it`** (live shell inside running container), **`docker logs`** (crash output), **`docker inspect`** (full JSON config/exit code/OOM flag), **`docker cp`**, and **`docker events`** (daemon event stream).
* **Real-world production use:** Diagnosing failed startups, permission errors, wrong env vars, broken DNS inside containers, and `OOMKilled` exits without guessing.
* **Cost:** **`$0.00` (Free)**.

---

## 1. Systematic Container Debugging
When a container fails or restarts, check `docker ps -a` → `docker logs` → `docker inspect` **before** exec-ing in.

---

## 2. How Does It Work?
1. **Core Commands:**
   * `docker exec -it api sh` (use `sh` if `bash` isn't installed; add `-u 0` locally only for root debugging)
   * `docker inspect api --format '{{.State.ExitCode}} OOM={{.State.OOMKilled}}'`
   * `docker diff api` (shows unexpected files written inside container)
   * `docker run --rm -it --entrypoint sh myapp:tag` (override crashing startup cmd!)
   * **Debug Distroless (no shell):** `docker run --rm -it --network container:api --pid container:api nicolaka/netshoot` (attaches network/debug tools cleanly!).

---

## 3. How It Is Used in Real-World Production Apps
* **Read-Only Prod Discipline:** Debug read-only—never permanently edit code inside a live container; fix the Dockerfile/config and redeploy!

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
