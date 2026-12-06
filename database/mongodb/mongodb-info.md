# MongoDB (Document NoSQL Database)

## Short Summary (TL;DR)
* **What it is:** The leading **document-oriented NoSQL database**—stores flexible, schema-less JSON-like **BSON documents** inside **Collections** instead of rigid SQL tables.
* **How it works:** Runs as a **Replica Set** (Primary + 2 Secondaries for automatic election/failover) with optional **Sharding** across clusters, supporting rich queries, Aggregation Pipelines, TTL indexes (auto-expiring logs/sessions), and Change Streams.
* **Real-world production use:** Content management systems (CMS catalogs like Smart Hi-Tech), dynamic product attributes, event/audit logs, and Node.js/FastAPI apps needing rapid schema evolution.
* **Cost:** **MongoDB Community Server is `$0` (SSPL)**; **MongoDB Atlas** has a free `M0` tier (512 MB), shared `M10` dedicated starts at **`~$57/month`**, and production HA clusters run `$150–$500+/mo`.

---

## 1. What Is MongoDB?
**MongoDB** maps naturally to JavaScript/TypeScript/Python objects without ORM impedance mismatch, making it great for hierarchical or polymorphic data (like product catalogs with varying attributes).

---

## 2. How Does It Work?
1. **Replica Sets:** Minimum 3 nodes (Primary + 2 Secondaries) for automatic failover (`<10s`).
2. **Indexes & Aggregations:** Compound indexes (`ESR` rule: Equality $\rightarrow$ Sort $\rightarrow$ Range) and TTL indexes (`expireAfterSeconds`).

---

## 3. How It Is Used in Real-World Production Apps
* **MongoDB Atlas (Private Link):** Run on **MongoDB Atlas** connected via AWS/Azure/GCP Private Link (instead of self-hosting StatefulSets), with automated backups and strict schema validation (`$jsonSchema`).

---

## 4. What Is the Cost?
* **MongoDB Atlas `M0`:** **`$0/month`** (512 MB sandbox).
* **Dedicated Production (`M10`+ 3-node Replica Set):** Starts at **`~$57/month`**.
