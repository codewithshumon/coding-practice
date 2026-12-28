# Docker Port Mapping (`-p`, `EXPOSE` & Loopback Binding)

## Short Summary (TL;DR)
* **What it is:** Publishing a container's internal listening port onto a host IP and port (`-p HOST:CONTAINER`) so external traffic or host browsers can reach it.
* **How it works:** Docker installs DNAT/iptables rules (via `docker-proxy` / netfilter) forwarding host packets to the container's bridge IP and port. **`EXPOSE`** is only documentation—it publishes nothing!
* **Real-world production use:** Exposing reverse proxies on `80/443`, binding internal dev DBs strictly to **`127.0.0.1:5432:5432`** (so Docker doesn't bypass `ufw`!), and avoiding port collisions.
* **Cost:** **`$0.00` (Free)**.

---

## 1. What Is Port Mapping?
Containers have isolated network namespaces—without `-p` (or `ports:` in Compose), only other containers on the same Docker network can reach their ports.

---

## 2. How Does It Work?
1. **Syntax:** `-p 127.0.0.1:8080:3000` (bind loopback only — safe!), `-p 8080:3000` (binds `0.0.0.0`!), `-p 53:53/udp` (UDP).
2. **Critical Firewall Gotcha:** Publishing `-p 5432:5432` **bypasses `ufw`/`firewalld` rules on Linux** because Docker inserts rules directly in `DOCKER` iptables chains! Always bind `127.0.0.1:` for private services.
3. **App Must Bind `0.0.0.0`:** Inside the container, the app must listen on `0.0.0.0:3000` (not `127.0.0.1:3000`), otherwise forwarded traffic fails with connection reset.

---

## 3. How It Is Used in Real-World Production Apps
* **Single Entry Exposure:** Publish *only* NGINX/Caddy/Traefik on `80/443`; keep API/DB/Redis ports unexposed internally on the Docker network.

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
