# ELK Stack (Elasticsearch, Logstash & Kibana)

## Short Summary (TL;DR)
* **What it is:** The classic enterprise **full-text search & log analytics suite**: **Elasticsearch** (distributed JSON search/storage engine), **Logstash / Filebeat** (log ingestion & parsing), and **Kibana** (dashboards & Discover UI).
* **How it works:** Filebeat/Fluentd ships logs from servers/containers (often via Logstash or Kafka) into Elasticsearch indices, where full-text inverted indexing enables sub-second search and complex aggregations inside Kibana.
* **Real-world production use:** Powers high-speed full-text log search, security SIEM analytics, audit trails, and product search engines (e.g., e-commerce product catalogs in Bazrin/SaaS).
* **Cost:** **Self-hosted Elastic/OpenSearch is `$0` license** (OpenSearch is Apache-2.0), **but Elasticsearch requires heavy RAM/SSD compute** (`~$150–$600+/mo` in production); **AWS OpenSearch Service / Elastic Cloud** adds managed node costs.

---

## 1. What Is the ELK Stack?
* **Elasticsearch (or AWS OpenSearch):** Distributed NoSQL search engine indexing every word/field in JSON documents.
* **Logstash / Beats (Filebeat):** Parses, enriches (GeoIP, Grok), and ships logs.
* **Kibana:** Web UI for searching logs, building visualizations, and managing index lifecycle (ILM).

---

## 2. How Does It Work?
1. **Apps output structured JSON logs** to stdout (`{"level":"error","service":"node-api","traceId":"..."}`).
2. **Filebeat / Fluent Bit** ships logs to **Elasticsearch** (or via **Logstash** for heavy transforms).
3. **ILM (Index Lifecycle Management):** Rotates daily indices (`Hot` $\rightarrow$ `Warm` $\rightarrow$ `Delete` after 30 days) so disks never fill up.

---

## 3. How It Is Used in Real-World Production Apps
* **ELK vs. Loki Decision:** Use **Loki** when you mainly want cheap Kubernetes Pod log aggregation; use **ELK / OpenSearch** when you need blazing-fast full-text search across massive unstructured data, complex Kibana aggregations, or e-commerce search.

---

## 4. What Is the Cost?
* **OpenSearch / Self-Hosted Elastic:** `$0` software license, **high compute/RAM cost** (Java heap + fast SSDs).
* **Elastic Cloud / AWS OpenSearch:** Starts around `~$30–$100/mo` (small single node) to `~$400+/mo` (3-node HA production cluster).
