# Azure Database for PostgreSQL (Flexible Server)

## Short Summary (TL;DR)
* **What it is:** Azure's managed PostgreSQL service (the Azure equivalent of **AWS RDS PostgreSQL**)—handles OS/DB patching, automated backups, PITR, and Zone-Redundant High Availability.
* **How it works:** Deployed in **Private Access (VNet Integration)** mode inside a delegated VNet subnet (`public_network_access_enabled = false`), with **Zone-Redundant HA** maintaining a synchronous standby in a second Availability Zone.
* **Real-world production use:** Primary OLTP database for AKS microservices (`node-api`, `python-api`, `go-api`) using **PgBouncer** (built-in!) and **Entra ID authentication** (passwordless DB login!).
* **Cost:** Billed by vCPU/RAM + storage (`Standard_B1ms` Burstable ≈ `~$12–$15/mo` for dev; `Standard_D2ds_v5` General Purpose ≈ `~$130/mo` Single-Zone, **doubled to `~$260/mo` for Zone-Redundant HA**).

---

## 1. What Is Azure Database for PostgreSQL?
**Azure Database for PostgreSQL — Flexible Server** is Microsoft's recommended managed Postgres engine. Unlike AWS RDS (where you need RDS Proxy separately), Flexible Server includes **built-in PgBouncer** connection pooling!

---

## 2. How Does It Work?
1. **Private VNet Integration:** Lives inside a delegated subnet (`10.10.20.0/24`) with Private DNS (`*.postgres.database.azure.com`).
2. **Zone-Redundant HA:** Synchronous replication to a standby server in another AZ with automatic ~60–120s failover.
3. **PITR Backups:** 7–35 days of point-in-time recovery + optional geo-redundant backups.

---

## 3. How It Is Used in Real-World Production Apps
* **Passwordless Auth:** AKS Pods authenticate to Postgres using **Entra ID Managed Identity** tokens instead of static passwords.
* **Production Best Practices:** Enable **Zone-Redundant HA**, **PgBouncer**, and **Resource Locks (`CanNotDelete`)** on prod databases.

---

## 4. What Is the Cost?
* **Burstable (`B1ms`, dev only):** `~$12–$15/month`.
* **General Purpose (`D2ds_v5`, 2 vCPU / 8 GB):** `~$130/month` (Single-AZ) $\rightarrow$ **`~$260/month` (Zone-Redundant HA)**.
* **Storage:** `~$0.115/GB-month` (+ backup storage beyond 100% of DB size at `~$0.095/GB-mo`).
* **1-yr / 3-yr Reserved Capacity:** Save ~35%–60%.
