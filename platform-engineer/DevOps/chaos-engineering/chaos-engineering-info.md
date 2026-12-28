# Chaos Engineering (Controlled Failure Testing & GameDays)

## Short Summary (TL;DR)
* **What it is:** Deliberately injecting **small, controlled real-world faults** (killing pods, adding network latency, dropping DNS/AZ access) to discover hidden weaknesses *before* unexpected outages expose them.
* **How it works:** Follows a scientific loop: **Define steady-state hypothesis (SLI) → Inject small fault → Observe metrics/alerts → Abort immediately if blast radius exceeded → Fix weaknesses found**.
* **Real-world production use:** Proving Kubernetes auto-healing, Multi-AZ RDS failover, timeout/retry/circuit-breaker settings, and on-call alert pipelines actually work!
* **Cost:** **Chaos Mesh / LitmusChaos (OSS) are `$0.00`**; AWS Fault Injection Service (FIS) charges `$0.10/action-minute`.

---

## 1. Chaos Engineering Is NOT Randomly Breaking Prod!
Never start by shutting down production databases at noon! Start small in `staging`, automate instant abort conditions, and expand confidence methodically.

---

## 2. How Does It Work?
1. **Common Experiments:**
   * Kill a replica Pod (`kubectl delete pod`) → did traffic stay 100% 200 OK?
   * Inject `500ms` latency / 5% packet loss to Redis/dependency → do timeouts & fallbacks work or cascade?
   * Block one AZ / drain a node → did PDBs, Karpenter, and ALB health checks recover cleanly?
   * Verify **backup restore** & **alert firing** (does PagerDuty actually ring?!).
2. **Tools:** **Chaos Mesh** / **LitmusChaos** (Kubernetes), **AWS Fault Injection Service (FIS)** (EC2/EKS/RDS AZ failures), **Toxiproxy** (network faults in CI).

---

## 3. How It Is Used in Real-World Production Apps
* **Scheduled GameDays:** Run one focused 60-minute hypothesis test per quarter to keep resilience muscles sharp and uncover stale runbooks.

---

## 4. What Is the Cost?
* **Chaos Mesh / Litmus / Toxiproxy:** **`$0.00` (Free & Open Source)**.
