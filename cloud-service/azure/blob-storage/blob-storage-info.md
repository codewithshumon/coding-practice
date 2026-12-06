# Azure Blob Storage

## Short Summary (TL;DR)
* **What it is:** Azure's massively scalable, serverless **object storage** service (the Azure equivalent of **AWS S3**) for unstructured files: images, videos, backups, logs, static websites, and Terraform state.
* **How it works:** Data lives inside a **Storage Account** $\rightarrow$ **Containers** $\rightarrow$ **Blobs** (Block, Append, or Page blobs), replicated across zones/regions (`LRS`, `ZRS`, `GRS`) with access controlled by **Entra ID RBAC** or short-lived **SAS tokens**.
* **Real-world production use:** Direct browser uploads via SAS URLs, Terraform remote state (`azurerm` backend), static React/Next.js frontends behind Azure Front Door, and database/log archives.
* **Cost:** **Hot tier is `~$0.018–$0.0208/GB-month`**, **Cool is `~$0.01/GB-month`**, **Archive is `~$0.00099/GB-month`** (LRS), plus tiny per-10,000 transaction fees and outbound internet egress (`~$0.087/GB`).

---

## 1. What Is Azure Blob Storage?
**Azure Blob Storage** stores binary large objects (blobs) inside **Storage Accounts**. Just like AWS S3, you never provision disk sizes and get 11+ nines of durability.

---

## 2. How Does It Work?
1. **Hierarchy:** `Subscription` $\rightarrow$ `Storage Account` (globally unique name) $\rightarrow$ `Container` (like an S3 bucket) $\rightarrow$ `Blob` (file).
2. **Redundancy Options:**
   * **`LRS` (Locally Redundant):** 3 copies in 1 datacenter (cheapest, dev/temp data).
   * **`ZRS` (Zone Redundant):** 3 copies across **3 Availability Zones** (recommended for production!).
   * **`GRS` / `GZRS`:** Replicated asynchronously to a paired Azure region hundreds of miles away for DR.
3. **Access Tiers & Lifecycle:** `Hot` (frequent) $\rightarrow$ `Cool` (30+ days) $\rightarrow$ `Cold` (90+ days) $\rightarrow$ `Archive` (180+ days, offline, hours to rehydrate).

---

## 3. How It Is Used in Real-World Production Apps
* **Terraform Remote State:** Every Azure Terraform project stores `terraform.tfstate` in a versioned, soft-deleted Blob Container with native blob leasing (locking).
* **Private Media + SAS Tokens:** Backend API generates a 5-minute **User Delegation SAS URL** (signed with Entra ID) so users upload directly to Blob Storage.
* **Production Best Practices:**
  * Disable **Allow Blob Public Access** at the Storage Account level—serve static assets through **Azure Front Door + Private Endpoint**.
  * Enable **Blob Versioning** and **Soft Delete** (7–30 days) to recover from accidental overwrites/deletes.

---

## 4. What Is the Cost?
* **Storage (`LRS` per GB-month):** Hot `~$0.018/GB`, Cool `~$0.01/GB`, Archive `~$0.00099/GB` (`ZRS` is ~25% more).
* **Transactions:** Write operations `~$0.05–$0.065` per 10,000; Read operations `~$0.004` per 10,000.
* **Data Egress:** Ingress is **free**; outbound internet egress is `~$0.087/GB` (first 100 GB/month free).

**Free Tier:** 5 GB of LRS Hot Blob storage + 20,000 read/10,000 write ops/month for the first 12 months.
