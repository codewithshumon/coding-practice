# Container Logs (`stdout`/`stderr`, Log Drivers & Rotation)

## Short Summary (TL;DR)
* **What it is:** Capturing application output emitted to **`stdout` and `stderr`** rather than writing log files inside containers—then rotating and forwarding them off-host cleanly.
* **How it works:** Docker's default `json-file` logging driver writes logs on disk (`/var/lib/docker/containers/`); **always configure `max-size` and `max-file`**, or ship via Fluent Bit/Promtail/AWS `awslogs`.
* **Real-world production use:** Preventing silent disk-full outages on Docker hosts, emitting structured JSON logs for instant filtering in Loki/ELK/CloudWatch, and tracing container crashes with `docker logs --tail`.
* **Cost:** **`$0.00` (Free)**; central log ingestion priced per GB in cloud SaaS.

---

## 1. Why Containers Log to `stdout`/`stderr`
12-Factor apps treat logs as event streams—never bundle `logrotate` or write `/var/log/app.log` inside ephemeral containers where logs vanish on deletion.

---

## 2. How Does It Work?
1. **Inspection:** `docker logs -f --since 10m --tail 200 api` (works even after a container exited!).
2. **Mandatory Rotation (`/etc/docker/daemon.json`):**
   ```json
   {
     "log-driver": "json-file",
     "log-opts": { "max-size": "10m", "max-file": "3" }
   }
   ```
   *(Without this, Docker logs grow forever until the host disk hits 100%!)*
3. **Structured JSON:** Emit JSON lines (`timestamp`, `level`, `trace_id`, `msg`) so Loki/ELK/CloudWatch index fields cleanly.

---

## 3. How It Is Used in Real-World Production Apps
* **Cluster Collection:** In Kubernetes, `containerd` logs to `/var/log/pods/` rotated by kubelet, collected by **Fluent Bit / Grafana Alloy / OTel Collector**.

---

## 4. What Is the Cost?
* **Docker logging:** **`$0.00` (Free)**.
