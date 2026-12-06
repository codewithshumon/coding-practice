# RBAC & Multi-Tenancy (SaaS Isolation & Authorization)

## Short Summary (TL;DR)
* **What it is:** Designing secure **authorization (RBAC/ABAC)** and **multi-tenant data isolation** so multiple companies/merchants/schools safely share one SaaS platform (like Bazrin's 300+ merchants or Smart Academy's 2,000+ students) with zero cross-tenant data leaks.
* **How it works:** **RBAC** maps `User` $\rightarrow$ `Role` $\rightarrow$ `Permissions` (`orders:read`, `invoices:write`) scoped to a `tenant_id`; **Multi-Tenancy** isolates data via **Row-Level Isolation (`tenant_id` + PostgreSQL RLS)**, **Schema-per-Tenant**, or **Database-per-Tenant**.
* **Real-world production use:** Enforces tenant isolation at the database level (**PostgreSQL Row-Level Security / RLS**) so even a forgotten `WHERE tenant_id = ?` in NestJS/FastAPI/Go **cannot** leak another merchant's invoices!
* **Cost:** **`$0.00` (Architecture & PostgreSQL RLS are built-in)**; **Pooled Row-Level Multi-Tenancy** is the most cost-efficient (1 shared RDS + 1 shared EKS cluster for 1,000+ tenants!).

---

## 1. Multi-Tenancy Isolation Models
1. **Pooled (Shared DB + `tenant_id` + PostgreSQL RLS):** Cheapest and scales to 10,000+ tenants; enforce `tenant_id` automatically via **PostgreSQL Row-Level Security (`CREATE POLICY`)** + Prisma/TypeORM middleware.
2. **Bridge (Shared DB, Schema-per-Tenant):** Moderate isolation, harder migrations at 500+ tenants.
3. **Silo (Database-per-Tenant):** Highest isolation (enterprise/healthcare compliance), highest RDS cost.

---

## 2. RBAC vs. ABAC
* **RBAC (Role-Based):** `SuperAdmin`, `MerchantOwner`, `Cashier`, `Viewer` (simple, covers 90% of SaaS + Kubernetes RBAC).
* **ABAC (Attribute-Based):** Rules using attributes (`user.department == resource.department && user.tenant_id == resource.tenant_id`).

---

## 3. What Is the Cost?
* **Pooled Multi-Tenancy + Postgres RLS:** **`$0` extra software cost** and **lowest cloud bill** (1 shared cluster/DB serves hundreds of paying tenants).
