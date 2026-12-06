# TypeORM (TypeScript / NestJS ORM)

## Short Summary (TL;DR)
* **What it is:** A mature **Data Mapper & Active Record ORM** for TypeScript and JavaScript—deeply integrated with **NestJS** (`@nestjs/typeorm`), supporting PostgreSQL, MySQL, MariaDB, and SQL Server.
* **How it works:** You define TypeScript `@Entity()` classes with decorators (`@Column`, `@ManyToOne`, `@Index`), query via `Repository` or `QueryBuilder`, and manage schema changes with versioned **Migrations** (`typeorm migration:run`).
* **Real-world production use:** Standard ORM in enterprise NestJS microservices (like VoiceSeek `backend`), supporting complex SQL joins via `QueryBuilder`, pessimistic/optimistic locking, and Read Replica routing.
* **Cost:** **`$0.00` (100% Free & Open Source, MIT)**.

---

## 1. What Is TypeORM?
**TypeORM** lets NestJS developers define database tables as TypeScript classes with native dependency injection (`@InjectRepository(User)`).

---

## 2. How Does It Work?
1. **Production Safety Rule (`synchronize: false`):** **NEVER** set `synchronize: true` in production—it can silently drop columns and wipe data! Always use `migrationsRun: true` or explicit `typeorm migration:run` in CI/CD.
2. **`QueryBuilder`:** Generates parameterized SQL safely (`where('user.id = :id', { id })`) to prevent SQL injection.

---

## 3. How It Is Used in Real-World Production Apps
* **NestJS + PostgreSQL:** Configure connection pool limits (`extra: { max: 20 }`), `ssl: { rejectUnauthorized: true }` for RDS/Cloud SQL, and explicit migrations.

---

## 4. What Is the Cost?
* **TypeORM:** **`$0.00` (Free & Open Source)**.
