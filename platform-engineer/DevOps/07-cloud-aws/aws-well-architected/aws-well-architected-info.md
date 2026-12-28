# AWS Well-Architected Framework (6 Pillars & Design Reviews)

## Short Summary (TL;DR)
* **What it is:** AWS's official battle-tested blueprint of **6 architectural pillars** for reviewing, scoring, and continuously improving production cloud workloads.
* **How it works:** Evaluates designs across **Operational Excellence, Security, Reliability, Performance Efficiency, Cost Optimization, and Sustainability** via structured questions and trade-off analysis.
* **Real-world production use:** Running pre-launch architecture reviews, catching single points of failure/IAM gaps/cost waste early, and documenting real risks in the free **AWS Well-Architected Tool**.
* **Cost:** **`$0.00` (Free — docs & AWS Well-Architected Tool console)**.

---

## 1. The 6 Pillars Explained
1. **Operational Excellence:** IaC, CI/CD, runbooks, observability, small frequent reversible changes, blameless postmortems.
2. **Security:** Least-privilege IAM/SSO/OIDC, encryption in transit & at rest, VPC isolation, GuardDuty/CloudTrail, zero static secrets.
3. **Reliability:** Multi-AZ HA, auto-scaling, health checks, circuit breakers/retries, tested backups/DR, fault isolation.
4. **Performance Efficiency:** Right service fit (serverless vs containers vs DB), caching (CloudFront/Redis), Graviton, load testing.
5. **Cost Optimization:** Tagging, Budgets, right-sizing, Spot/Savings Plans, lifecycle policies, VPC Gateway Endpoints.
6. **Sustainability:** Scale to zero when idle, ARM64/Graviton efficiency, minimize redundant copies and idle test envs.

---

## 2. How It Is Used in Real-World Production Apps
* **Interview & Design Gold:** Frame architecture answers around *trade-offs* across these 6 pillars (e.g., Multi-Region improves Reliability but increases Cost and write Latency).

---

## 3. What Is the Cost?
* **`$0.00` (Free)**.
