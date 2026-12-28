# Docker Volumes (Managed Persistent Container Storage)

## Short Summary (TL;DR)
* **What it is:** Docker-managed persistent storage stored outside a container's ephemeral writable layer (under `/var/lib/docker/volumes/` on Linux), surviving container restarts, upgrades, and removals.
* **How it works:** Created via `docker volume create pgdata` or declared in `compose.yaml` (`volumes:`) and mounted into container paths (`-v pgdata:/var/lib/postgresql/data`).
* **Real-world production use:** Persisting local dev databases (Postgres, Redis, Prometheus, Grafana), sharing artifacts between containers, and running isolated volume backups.
* **Cost:** **`$0.00` (Free — uses host disk)**.

---

## 1. What Are Docker Volumes?
Containers are ephemeral; deleting a container destroys its internal writable layer. Named volumes decouple durable data from replaceable containers.

---

## 2. How Does It Work?
1. **Named vs Anonymous:** Always use **named volumes** (`pgdata:/data`) instead of anonymous hash volumes (`-v /data`) so upgrades stay predictable and clean.
2. **Backup Pattern:** Run a helper container mounting the volume read-only + local folder to tar/gzip: `docker run --rm -v pgdata:/data:ro -v $(pwd):/backup alpine tar -czf /backup/pgdata.tar.gz -C /data .`.
3. **Cleanup Caution:** `docker volume prune` removes unused volumes—double check before running!

---

## 3. How It Is Used in Real-World Production Apps
* **Cloud Reality:** In production clusters, prefer managed DBs (RDS/ElastiCache) or **Kubernetes PVCs** backed by EBS/EFS rather than local Docker host volumes.

---

## 4. What Is the Cost?
* **`$0.00` (Free — host disk only)**.
