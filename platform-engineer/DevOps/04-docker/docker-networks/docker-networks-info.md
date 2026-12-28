# Docker Networks (Bridge, Host, None, Overlay & Container DNS)

## Short Summary (TL;DR)
* **What it is:** Software-defined virtual networks letting containers communicate securely with each other, the host, and the internet—with built-in service discovery DNS on user-defined networks.
* **How it works:** Drivers include **`bridge`** (default isolated subnet per host), **`host`** (shares host network stack directly), **`none`** (zero network), and **`overlay`** (multi-host Swarm).
* **Real-world production use:** Isolating `frontend` (proxy + web) from `backend` (API + DB with `internal: true`) in Compose so databases are unreachable directly from the internet.
* **Cost:** **`$0.00` (Free)**.

---

## 1. What Are Docker Networks?
Always create a **user-defined bridge network** (Compose does this automatically) rather than relying on the legacy default `bridge`, because only user-defined networks provide **automatic DNS by container/service name**.

---

## 2. How Does It Work?
1. **Drivers:**
   * **User-defined `bridge`:** `api` reaches `postgres:5432` by name; isolated from other Compose projects.
   * **`host`:** Zero NAT overhead, no port mapping (Linux only); loses port isolation.
   * **`none`:** Air-gapped sandbox for batch/untrusted tasks.
2. **Internal Networks:** Setting `internal: true` blocks outbound internet access for DB/cache networks.
3. **Inspect:** `docker network ls`, `docker network inspect <net>`.

---

## 3. How It Is Used in Real-World Production Apps
* **Least-Privilege Tiers:** Place proxy on `public` + `app` networks, API on `app` + `data`, and DB strictly on `data` (`internal: true`).

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
