# MySQL (Relational SQL Database)

## Short Summary (TL;DR)
* **What it is:** The most widely deployed open-source **relational database (RDBMS)** powering web applications, e-commerce, and high-read SaaS platforms (plus **MariaDB** and **Amazon Aurora MySQL**).
* **How it works:** Uses the **InnoDB** storage engine (ACID transactions, row-level locking, foreign keys, redo/undo logs) with primary-replica binlog replication and clustered primary-key B-Tree indexes.
* **Real-world production use:** Powers high-read web apps, Laravel/WordPress/Spring Boot/NestJS backends, and **AWS RDS / Aurora MySQL** or **PlanetScale (Vitess)** horizontal sharding.
* **Cost:** **MySQL Community Edition is `$0.00` (GPLv2)**; managed RDS/Cloud SQL MySQL runs `~$12/mo` (dev) to `~$250/mo` (Multi-AZ HA).

---

## 1. What Is MySQL?
**MySQL** is known for fast read performance, simple replication, and massive ecosystem support across every cloud provider.

---

## 2. How Does It Work?
1. **InnoDB Engine:** Clustered index on the `PRIMARY KEY` (always use `BIGINT` or sequential `UUIDv7`—random `UUIDv4` primary keys fragment InnoDB B-Trees!).
2. **UTF8MB4:** Always use `utf8mb4` character set in production to support emojis and full Unicode.

---

## 3. How It Is Used in Real-World Production Apps
* **Managed Multi-AZ + Read Replicas:** Write to Primary, route heavy `SELECT` traffic to Read Replicas, and run zero-downtime schema migrations (`gh-ost` / `pt-online-schema-change`) on large tables.

---

## 4. What Is the Cost?
* **MySQL Community / MariaDB:** **`$0.00` (Free)**.
* **Managed Cloud (RDS / Cloud SQL):** `~$12/mo` (dev) to `~$250/mo` (Multi-AZ HA).
