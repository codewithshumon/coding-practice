# AWS Cost Management (Budgets, FinOps, Tagging & Savings)

## Short Summary (TL;DR)
* **What it is:** The practices and AWS tools (**Budgets, Cost Explorer, Cost Anomaly Detection, Trusted Advisor, Compute Optimizer**) used to prevent surprise bills and optimize cloud unit costs.
* **How it works:** Enforce cost-allocation **tags** (`env`, `team`, `app`), set proactive **Budget alerts** (50%, 80%, 100%, forecasted) routed to SNS/email/Slack, and continuously right-size idle/overprovisioned infra.
* **Real-world production use:** Catching runaway NAT Gateways, forgotten EBS/EIP/RDS/EKS resources, noisy CloudWatch logs, and saving **30–70%** with Graviton, Spot, Savings Plans, and non-prod shutdowns.
* **Cost:** **First 2 AWS Budgets + Cost Explorer + Anomaly Detection are `$0.00` (Free!)**.

---

## 1. Biggest Hidden AWS Bill Killers
1. Idle **NAT Gateways** (`~$33/mo/AZ` + `$0.045/GB` without S3/DynamoDB Gateway Endpoints!).
2. Idle **EKS clusters** (`~$73/mo` each; even more on extended support!).
3. **CloudWatch Logs** with `Never Expire` + verbose DEBUG logs (`$0.50/GB`).
4. Forgotten **unattached EBS volumes, snapshots, ALBs, RDS, and public IPv4s** (`$3.60/mo` each!).
5. **Cross-AZ data transfer** between chatty services (`$0.01/GB` each direction!).

---

## 2. How Does It Work?
1. **Day-1 Guardrail:** Create an **AWS Budget** at e.g. `$10` / `$50` / `$100` sending **actual AND forecasted** alerts to SNS + email + Slack.
2. **Tag Everything (via Terraform `default_tags`):** `Environment`, `Owner`, `Service`, `ManagedBy=terraform`.
3. **Top Savings Levers:** Graviton (`arm64`, 20–40% savings) → Right-size CPU/RAM → Stop non-prod at night (65% savings) → Spot for stateless/CI (60–90%) → Savings Plans for steady baseline.

---

## 3. How It Is Used in Real-World Production Apps
* **Shift-Left FinOps:** Run **`infracost`** on Terraform PRs so engineers see the monthly `$` impact *before* merging!

---

## 4. What Is the Cost?
* **Budgets (first 2) / Cost Explorer:** **`$0.00` (Free)**.
