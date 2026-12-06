# Prisma (Type-Safe TypeScript / Node.js ORM)

## Short Summary (TL;DR)
* **What it is:** A modern, **schema-first, fully type-safe ORM** for Node.js & TypeScript (NestJS, Next.js, Express, Fastify) supporting PostgreSQL, MySQL, MongoDB, and SQL Server.
* **How it works:** You define models in `schema.prisma`, run `prisma generate` to auto-generate a strongly typed **Prisma Client** (catching column typos at compile time!), and run `prisma migrate deploy` in CI/CD for versioned SQL migrations.
* **Real-world production use:** Powers NestJS/Next.js backends (Smart Academy, SaaS APIs) with compile-time TypeScript safety, transaction support (`$transaction`), and connection pooling (**PgBouncer** / **Prisma Accelerate**).
* **Cost:** **Prisma ORM CLI & Client are `$0.00` (Free & Open Source, Apache-2.0)**; optional **Prisma Accelerate / Pulse** SaaS starts with a free tier and `$29+/mo` paid.

---

## 1. What Is Prisma?
**Prisma** replaces brittle raw SQL strings and untyped ORM models with an auto-generated TypeScript client derived directly from `schema.prisma`.

---

## 2. How Does It Work?
1. **`prisma migrate dev` (Local):** Generates SQL migration files inside `prisma/migrations/`.
2. **`prisma migrate deploy` (CI/CD & Prod):** Applies pending migrations safely (never `db push` in prod!).
3. **N+1 Prevention:** Use `include` / `select` carefully and set `connection_limit` in `DATABASE_URL` when running behind PgBouncer/Lambda.

---

## 3. How It Is Used in Real-World Production Apps
* **Docker Multi-Stage Note:** Run `npx prisma generate` during the `builder` stage, copy the generated client into the slim non-root runtime image, and run `npx prisma migrate deploy` as a pre-deploy CI/Job step before rolling out new Pods.

---

## 4. What Is the Cost?
* **Prisma ORM:** **`$0.00` (Free)**.
