# High Availability (HA) & Disaster Recovery (DR)

## Short Summary (TL;DR)
* **What it is:** Designing systems so **single hardware/zone failures cause zero downtime (HA)** and **catastrophic regional outages/ransomware recover within strict time & data-loss targets (DR)**.
* **How it works:** **HA** spreads stateless Pods (`replicas >= 2`, `PodDisruptionBudget`, `RollingUpdate`), Load Balancers, NAT Gateways, and synchronous Multi-AZ Databases across **2–3 Availability Zones**; **DR** defines **RTO** (max recovery time) and **RPO** (max data loss) using automated cross-region backups (**AWS Backup**), Read Replicas, and Route 53 failover.
* **Real-world production use:** Sustaining **99.9%+ uptime** even during Kubernetes node OS upgrades (`kubectl drain`), AWS AZ outages, or accidental database drops.
* **Cost:** Multi-AZ HA typically adds **~30%–100%** to stateful DB/NAT costs (`$125` $\rightarrow$ `$250/mo` RDS Multi-AZ); **Backup & Restore DR** is cheap (`~$0.05/GB-mo`), while **Multi-Region Active-Active** doubles infrastructure cost.

---

## 1. HA vs. DR (Know the Difference!)
* **High Availability (HA — Same Region, Multi-AZ):** Automatic failover in seconds/minutes with zero manual intervention (`RPO = 0`, `RTO ≈ 60s`).
* **Disaster Recovery (DR — Cross-Region):** Survives an entire AWS region outage or ransomware attack using **RTO** (Recovery Time Objective) and **RPO** (Recovery Point Objective).

---

## 2. DR Tiers (From Cheapest to Fastest)
1. **Backup & Restore (`RTO: hours`, `RPO: 5–60 min`):** Cross-region automated RDS/EBS backups + Terraform to rebuild infra in `us-west-2` (cheapest, used by 90% of SaaS apps).
2. **Pilot Light / Warm Standby (`RTO: minutes`):** Minimal RDS Read Replica + scaled-down K8s running in DR region.
3. **Multi-Region Active-Active (`RTO: ~0`, `RPO: ~0`):** Full stack live in 2+ regions behind Global LB / Route 53 (highest cost, used by banking/global platforms).

---

## 3. What Is the Cost?
* **Multi-AZ RDS + 2+ Pod Replicas:** ~1.5x–2x single-AZ baseline.
* **Cross-Region Backups (AWS Backup / S3 CRR):** `~$0.02/GB` transfer + `~$0.05/GB-mo` snapshot storage.
