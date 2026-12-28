# Kubernetes StatefulSets (Ordered, Stable Identity & Storage)

## Short Summary (TL;DR)
* **What it is:** The Kubernetes workload controller for **stateful, clustered applications** that require stable hostnames, ordered startup/shutdown, and dedicated persistent storage per replica.
* **How it works:** Creates predictable Pods (`db-0`, `db-1`, `db-2`), pairs each with a **sticky PVC** (`data-db-0`) via `volumeClaimTemplates`, and uses a **Headless Service** for per-Pod DNS (`db-0.db.ns.svc.cluster.local`).
* **Real-world production use:** Running Kafka, Elasticsearch/OpenSearch, Redis Sentinel/Valkey, RabbitMQ, Prometheus, or self-managed Postgres operators inside Kubernetes.
* **Cost:** **`$0.00` (Free — core K8s object)**; billed by node compute + PVCs.

---

## 1. StatefulSet vs Deployment
Deployments treat Pods like cattle (interchangeable, random IDs, shared/no disk). StatefulSets give each Pod a unique sticky name and personal disk that follows it across restarts.

---

## 2. How Does It Work?
1. **Guaranteed Ordering:** Starts `0 → 1 → 2` sequentially (waiting for Ready) and scales down/terminates `2 → 1 → 0`.
2. **Sticky PVCs:** Deleting or scaling down a StatefulSet **never auto-deletes its PVCs** (intentional safety net against data loss).
3. **Headless Service (`clusterIP: None`):** Exposes individual Pod DNS records so cluster peers find primary/replicas reliably.

---

## 3. How It Is Used in Real-World Production Apps
* **Managed DB Rule:** Prefer **RDS/ElastiCache** for databases when on AWS—use StatefulSets (or operators like CloudNativePG) when you specifically need cluster-native control or lower cost.

---

## 4. What Is the Cost?
* **`$0.00` (Free — pay for PVCs + compute)**.
