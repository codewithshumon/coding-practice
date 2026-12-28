# Kubernetes Liveness, Readiness & Startup Probes

## Short Summary (TL;DR)
* **What it is:** Active health checks telling Kubernetes when to **start checking a slow container (`startupProbe`)**, **send user traffic (`readinessProbe`)**, and **restart a deadlocked container (`livenessProbe`)**.
* **How it works:** Kubelet sends `httpGet`, `tcpSocket`, `grpc`, or `exec` checks at `periodSeconds`; exceeding `failureThreshold` triggers traffic removal (readiness) or container restart (liveness).
* **Real-world production use:** Preventing 502 errors during rolling deploys, avoiding premature kills on slow JVM/Spring bootups, and auto-restarting deadlocked processes.
* **Cost:** **`$0.00` (Free — built into kubelet)**.

---

## 1. The 3 Probes Explained
* **`startupProbe`:** Disables liveness/readiness until slow initial boot finishes (prevents restart loops!).
* **`readinessProbe`:** Controls **Service Endpoint membership**—fail = remove Pod from LB traffic *without* restarting it.
* **`livenessProbe`:** Controls **container restarts**—fail = kill & restart container.

---

## 2. How Does It Work?
1. **CRITICAL Anti-Pattern:** **Never make `livenessProbe` check your database/Redis!** If RDS blips for 10 seconds, liveness restarts *every single API Pod simultaneously* (cascading outage!). Check dependencies in **`readinessProbe`** only (shallow self-check in `livenessProbe`).
2. **Graceful Drain:** Pair probes with `terminationGracePeriodSeconds` and a brief `preStop` sleep so LB routes stop before the server closes sockets.

---

## 3. How It Is Used in Real-World Production Apps
* **Zero-Downtime Deploys:** Expose `/livez` (process alive) and `/readyz` (app warmed up & deps reachable) separately on every microservice.

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
