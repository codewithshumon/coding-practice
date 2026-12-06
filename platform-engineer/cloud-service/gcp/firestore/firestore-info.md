# Google Cloud Firestore (Serverless NoSQL)

## Short Summary (TL;DR)
* **What it is:** GCP's serverless, auto-scaling **NoSQL document database** (the GCP equivalent of **AWS DynamoDB** / **Azure Cosmos DB**) with real-time sync and strong multi-region consistency.
* **How it works:** Stores JSON-like **Documents** inside **Collections** (scales automatically to millions of concurrent connections with zero servers or capacity planning), supporting **TTL** auto-expiration and **Eventarc** triggers.
* **Real-world production use:** User profiles, mobile/web real-time state, session/metadata stores, and serverless Cloud Run / Cloud Functions backends.
* **Cost:** **Permanent Always-Free tier of 1 GB storage + 50,000 reads + 20,000 writes + 20,000 deletes per DAY**; after that **`$0.06` per 100k reads**, **`$0.18` per 100k writes**, and **`$0.18/GB-month`** storage.

---

## 1. What Is Firestore?
**Cloud Firestore** (in Native or Datastore mode) is Google's zero-ops NoSQL database, offering ACID transactions, automatic multi-region replication, and `$0` idle cost.

---

## 2. How Does It Work?
1. **Collections & Documents:** Flexible schema with automatic indexing for fast queries.
2. **Multi-Region (`nam5` / `eur3`) vs. Regional:** Multi-region replicates across multiple US/EU regions with a 99.999% SLA.

---

## 3. How It Is Used in Real-World Production Apps
* **Serverless App Metadata & Real-Time Features:** Cloud Run APIs use Firestore for flexible metadata, feature flags, and live chat/notification state.

---

## 4. What Is the Cost?
* **Always-Free Daily Quota:** **1 GB storage** + **50k reads/day** + **20k writes/day** + **20k deletes/day** FREE.
* **Paid (`us-central1`):** `$0.06` per 100,000 reads, `$0.18` per 100,000 writes, `$0.18/GB-month` storage.
