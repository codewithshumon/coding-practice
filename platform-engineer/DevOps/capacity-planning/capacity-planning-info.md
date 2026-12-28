# Capacity Planning (Forecasting, Load Testing & Headroom)

## Short Summary (TL;DR)
* **What it is:** Proactive engineering analysis ensuring compute, memory, **database connections/storage, IPs/CIDRs, API quotas, and cloud service limits** stay comfortably ahead of peak traffic growth.
* **How it works:** Combines historical growth trends (Prometheus/Cost Explorer) + realistic **load testing (`k6`, `Locust`, `Vegeta`)** to identify bottlenecks and saturation limits *before* launches, Black Friday, or viral spikes.
* **Real-world production use:** Preventing nasty launch-day surprises like hitting AWS vCPU/NAT port/EKS subnet IP limits, Postgres `max_connections`, or Redis maxmemory eviction storms.
* **Cost:** **Load testing tools (`k6`, `Locust`) are `$0.00` (OSS)** — prevents both outages and over-provisioning waste!

---

## 1. Capacity ≠ Just Adding More CPU
The #1 things that break at 5x traffic aren't usually CPU—they are **hidden hard ceilings**: DB connections, RDS IOPS/storage, subnet IP exhaustion, third-party API rate limits, AWS Service Quotas, and NAT ephemeral ports!

---

## 2. How Does It Work?
1. **Track Headroom Quarterly:** Audit RDS storage/IOPS, subnet free IPs, AWS Service Quotas (vCPU, ENI, EIP), connection pools, TLS/queue throughput.
2. **Load Testing (`k6`):** Ramp traffic steadily (`1x → 2x → 5x → break`) in a prod-like staging env—measure exact RPS breakpoint, p99 latency, and bottleneck metric!
3. **Rule of Thumb (N+1 / N+2):** Size fleets so losing **1 full AZ** still leaves enough healthy headroom to absorb 100% of peak traffic safely.

---

## 3. How It Is Used in Real-World Production Apps
* **Launch Readiness Review:** Before big marketing events, verify quotas, pre-warm ASGs/ALBs/caches, and schedule rollback playbooks.

---

## 4. What Is the Cost?
* **`k6` / `Locust` / `Vegeta`:** **`$0.00` (Free & Open Source)**.
