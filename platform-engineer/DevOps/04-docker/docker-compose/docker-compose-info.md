# Docker Compose (Multi-Container Local Stacks)

## Short Summary (TL;DR)
* **What it is:** A declarative YAML tool (`compose.yaml`) for defining, networking, and running **multi-container applications** (app + DB + Redis + proxy) with a single command (`docker compose up`).
* **How it works:** Automatically creates a shared bridge network with built-in DNS (containers reach each other by service name like `postgres:5432`), manages named volumes, env files, and startup ordering (`depends_on` + `condition: service_healthy`).
* **Real-world production use:** Mirroring production stacks locally for dev/integration testing, running CI test suites, and hosting small single-server apps.
* **Cost:** **`$0.00` (Free & Open Source — `docker compose` v2 plugin)**.

---

## 1. What Is Docker Compose?
Compose eliminates memorizing 5 separate `docker run` commands and flags—turning your whole local stack into version-controlled YAML.

---

## 2. How Does It Work?
1. **Core Commands:** `docker compose up -d --build`, `logs -f api`, `ps`, `exec api sh`, `down` (stops & keeps volumes), `down -v` (deletes volumes!).
2. **Healthy Ordering:** Pair `healthcheck:` on `postgres` with `depends_on: { postgres: { condition: service_healthy } }` so APIs don't crash waiting for DB init.
3. **Profiles & Watch:** Use `profiles:` for optional tools (pgAdmin, mailhog) and `develop.watch` for instant hot-reload syncing.

---

## 3. How It Is Used in Real-World Production Apps
* **Local Dev & CI:** Great for local stacks and small single-VPS deploys; for multi-node HA, auto-scaling, and rolling updates, use **Kubernetes** or **ECS**.

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
