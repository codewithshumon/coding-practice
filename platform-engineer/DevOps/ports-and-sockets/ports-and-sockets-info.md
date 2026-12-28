# Ports & Sockets (TCP/UDP Endpoints & Ephemeral Ranges)

## Short Summary (TL;DR)
* **What it is:** A **port** (0–65535) identifies a specific application service on a host; a **socket** is the live communication endpoint formed by the 5-tuple `(protocol, src_ip, src_port, dst_ip, dst_port)`.
* **How it works:** Servers bind to well-known/registered listening ports (`80`, `443`, `5432`); clients automatically pick temporary **ephemeral ports** (`32768–60999` on Linux) for outbound connections.
* **Real-world production use:** Configuring Docker `-p host:container` mappings, firewall/Security Group rules, Kubernetes `containerPort`/`targetPort`, and preventing port-exhaustion on busy proxies.
* **Cost:** **`$0.00` (Free — OS networking concept)**.

---

## 1. What Are Ports & Sockets?
One IP address can host dozens of services simultaneously because ports multiplex connections to the exact listening process.

---

## 2. How Does It Work?
1. **Common DevOps Ports:** `22` (SSH), `53` (DNS), `80` (HTTP), `443` (HTTPS), `2379/2380` (etcd), `3306` (MySQL), `5432` (PostgreSQL), `6379` (Redis/Valkey), `6443` (K8s API), `9090` (Prometheus), `3000` (Grafana).
2. **Privileged Ports:** Ports `< 1024` traditionally require root or `CAP_NET_BIND_SERVICE` (in containers, bind to `8080` as non-root instead).
3. **Bind Address:** `127.0.0.1:8080` accepts local connections only; `0.0.0.0:8080` accepts traffic on all interfaces (required inside containers).

---

## 3. How It Is Used in Real-World Production Apps
* **Inspect Conflicts:** Fix `address already in use` errors via `ss -tulnp | grep :8080` and verify ephemeral range headroom under high concurrency.

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
