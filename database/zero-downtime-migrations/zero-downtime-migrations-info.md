# Zero-Downtime Database Migrations (Expand & Contract Pattern)

## Short Summary (TL;DR)
* **What it is:** A disciplined migration strategy (**Expand $\rightarrow$ Migrate $\rightarrow$ Contract**) that lets you evolve PostgreSQL/MySQL schemas in production **while old and new application Pods are running simultaneously** during a `RollingUpdate`.
* **How it works:** Never rename/drop a column or lock a large table in one deploy! Instead: (1) **Expand** (add new nullable column/table + `CREATE INDEX CONCURRENTLY`), (2) **Dual-write & Backfill** in batches, (3) **Switch reads** to the new column, (4) **Contract** (drop old column in a later release).
* **Real-world production use:** Prevents 500 errors during Kubernetes/ECS rolling deployments (when `v1` and `v2` Pods both hit the same RDS database) and prevents `ACCESS EXCLUSIVE` table locks from freezing checkout/login traffic.
* **Cost:** **`$0.00` (Engineering practice)**—prevents costly production outages and failed rollbacks!

---

## 1. Why Naive Migrations Break Production
During a Kubernetes `RollingUpdate` (`maxUnavailable: 0, maxSurge: 1`), **`v1` Pods and `v2` Pods run at the exact same time!**
* If `v2` drops or renames `full_name` $\rightarrow$ `display_name`, every running `v1` Pod immediately throws `500 Internal Server Error`!
* If a migration runs `CREATE INDEX idx_orders_user ON orders(user_id)` (without `CONCURRENTLY`), Postgres locks all writes to `orders` until the index finishes!

---

## 2. Production Rules Every Senior Engineer Follows
1. **Use `CREATE INDEX CONCURRENTLY`** (Postgres) / `ALGORITHM=INPLACE, LOCK=NONE` (MySQL) on tables >100k rows.
2. **Set `lock_timeout = '3s'` & `statement_timeout = '30s'`** on migration sessions so a blocked migration fails fast instead of queuing behind every query and taking down the site!
3. **Batch Backfills:** Update 1,000 rows at a time (`sleep 50ms`) instead of `UPDATE users SET ...` on 10 million rows in one giant transaction.

---

## 3. What Is the Cost?
* **Zero software cost (`$0.00`)**; saves hours of emergency downtime and broken rollbacks.
