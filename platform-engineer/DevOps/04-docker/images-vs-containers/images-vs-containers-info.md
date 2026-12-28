# Docker Images vs Containers (Layers, Runtime & Lifecycle)

## Short Summary (TL;DR)
* **What it is:** A **Docker image** is an immutable, read-only packaged template (app + runtime + libs); a **container** is a live, isolated running instance created from that image.
* **How it works:** Images stack read-only **OCI layers**; starting a container mounts a thin writable **copy-on-write (OverlayFS)** layer on top and isolates the process via Linux **namespaces & cgroups**.
* **Real-world production use:** Building one immutable image per Git commit (`sha-abc1234`), promoting that exact image from `dev` → `staging` → `prod`, and running 1 or 100 identical container replicas.
* **Cost:** **`$0.00` (Free — Docker Engine / containerd / OCI)**.

---

## 1. Images vs Containers
Think OOP: an **image** is a `class` (immutable blueprint stored in a registry); a **container** is an `object` (running process in memory/CPU).

---

## 2. How Does It Work?
1. **Immutability:** You never "patch" a running container—rebuild the image, push a new tag, and replace the container.
2. **Ephemeral Writable Layer:** Any data written inside a container disappears when deleted—persist state in **volumes** or managed DBs.
3. **Lifecycle:** `docker pull` → `create` → `start` (or `run`) → `stop` (`SIGTERM` then `SIGKILL`) → `rm`.

---

## 3. How It Is Used in Real-World Production Apps
* **Write Once, Run Anywhere:** The exact image digest tested in staging runs unchanged in production EKS/ECS clusters.

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
