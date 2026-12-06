# GORM (Go Object-Relational Mapper)

## Short Summary (TL;DR)
* **What it is:** The most popular, developer-friendly **ORM for Go (Golang)**—works seamlessly with Gin/Echo/Fiber microservices and PostgreSQL, MySQL, and SQLite.
* **How it works:** Maps Go `struct`s with struct tags (``gorm:"primaryKey;index"``) to SQL tables, builds parameterized SQL queries (`db.WithContext(ctx).Where(...).Find(&users)`), and uses Go's `database/sql` connection pool (`SetMaxOpenConns`, `SetMaxIdleConns`).
* **Real-world production use:** Powers high-concurrency Go APIs (`dialer-service`, `go-api`) with context timeouts (`ctx`), transactions (`db.Transaction`), and `Preload`/`Joins`—paired with **`golang-migrate`** or **`goose`** for production schema migrations.
* **Cost:** **`$0.00` (100% Free & Open Source, MIT)**.

---

## 1. What Is GORM?
**GORM** speeds up Go backend development with clean struct mapping, hooks, batch inserts, and transaction helpers while still letting you drop down to raw SQL (`db.Raw(...)`) for hot paths.

---

## 2. How Does It Work?
1. **Always Pass `ctx` (`db.WithContext(ctx)`):** Ensures cancelled HTTP requests or timeouts immediately cancel slow PostgreSQL queries!
2. **Connection Pool Tuning:** Configure `sqlDB.SetMaxOpenConns(25)`, `SetMaxIdleConns(10)`, and `SetConnMaxLifetime(5 * time.Minute)` so Go Pods don't exhaust RDS connections.
3. **Migrations:** Use `AutoMigrate` only in local dev—use versioned SQL migrations (**`golang-migrate`** or **`Atlas`**) in production.

---

## 3. How It Is Used in Real-World Production Apps
* **Go Microservices + Postgres:** Compiled into a tiny `distroless:nonroot` container (~15–20 MB) talking to RDS/Cloud SQL over TLS.

---

## 4. What Is the Cost?
* **GORM:** **`$0.00` (Free & Open Source)**.
