# Docker Bind Mounts (Host Path Mapping & Caveats)

## Short Summary (TL;DR)
* **What it is:** Mounting an explicit **host file or directory path** directly into a container (`-v $(pwd)/src:/app/src`) so both host and container see live edits instantly.
* **How it works:** Unlike Docker-managed named volumes, bind mounts map a literal host path straight through the kernel VFS—prefer explicit `--mount type=bind,source=...,target=...,readonly` syntax.
* **Real-world production use:** Live hot-reloading source code during local dev, injecting read-only NGINX configs/TLS certs on a VPS, and mounting log paths.
* **Cost:** **`$0.00` (Free)**.

---

## 1. Bind Mounts vs Named Volumes
Use **bind mounts** when the *host* owns/edits the files (source code, config files); use **named volumes** when the *container* owns the data (database files).

---

## 2. How Does It Work?
1. **Read-Only Safety:** Always pass `:ro` / `readonly` for configs and certs so a compromised container cannot overwrite host files.
2. **Common Gotchas:**
   * **UID/GID mismatches:** Files written by root in a container become owned by root on Linux hosts—fix with `--user $(id -u):$(id -g)`.
   * **Shadowing:** Mounting an empty host dir hides files that existed at that path inside the image!
   * **Security:** **Never** casually mount `/var/run/docker.sock` into untrusted containers—it grants full root control over the host!

---

## 3. How It Is Used in Real-World Production Apps
* **VPS Config Injection:** Mount `/etc/nginx/conf.d:/etc/nginx/conf.d:ro` while keeping production app code baked immutably inside the image.

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
