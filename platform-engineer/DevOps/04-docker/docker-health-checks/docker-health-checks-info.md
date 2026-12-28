# Docker Health Checks (`HEALTHCHECK`, Retries & Self-Healing)

## Short Summary (TL;DR)
* **What it is:** A built-in probe (`HEALTHCHECK` in Dockerfile or `healthcheck:` in Compose) verifying the app inside a container is actually **responding properly**, not merely that its PID hasn't crashed.
* **How it works:** Runs a test command every `interval`; after `retries` consecutive failures (past `start-period`), Docker marks the container `unhealthy` (`docker ps`).
* **Real-world production use:** Waiting for Postgres/Redis readiness via `condition: service_healthy` in Compose and validating HTTP `/healthz` responses before routing traffic.
* **Cost:** **`$0.00` (Free)**.

---

## 1. Why Process Alive ≠ Healthy
A Node/Python server can be stuck in a deadlock or disconnected from its DB while its PID stays `Up`—a health check catches functional failure.

---

## 2. How Does It Work?
1. **Compose Example:**
   ```yaml
   healthcheck:
     test: ["CMD-SHELL", "curl -fsS http://127.0.0.1:8080/healthz || exit 1"]
     interval: 10s
     timeout: 3s
     retries: 3
     start_period: 20s
   ```
2. **Distroless Caveat:** Minimal/distroless images have no `curl` or shell—call your own binary (`["/app", "healthcheck"]`) or let **Kubernetes HTTP `livenessProbe`/`readinessProbe`** check externally.
3. **Note:** Standalone `docker run` reports `unhealthy` but does **not** automatically restart containers unless an orchestrator (K8s/Swarm/ECS) acts on it.

---

## 3. How It Is Used in Real-World Production Apps
* **K8s/ECS Integration:** In Kubernetes and ECS, prefer orchestrator-managed probes so traffic draining and pod restarts happen automatically.

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
