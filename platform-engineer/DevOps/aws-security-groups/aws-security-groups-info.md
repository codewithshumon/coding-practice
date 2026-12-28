# AWS Security Groups (Stateful ENI Firewalls & Chaining)

## Short Summary (TL;DR)
* **What it is:** AWS's **stateful virtual firewall** attached to EC2s, ALBs, RDS, ElastiCache, Lambda ENIs, and EKS Pods to control inbound and outbound traffic by protocol, port, and source.
* **How it works:** **Allow-only rules** (implicit deny everything else). Being **stateful**, allowed inbound requests automatically permit their return packets—no ephemeral return rules needed!
* **Real-world production use:** **SG-to-SG chaining** (`alb-sg` accepts `443` from `0.0.0.0/0` → `app-sg` accepts `8080` *only* from `alb-sg` → `db-sg` accepts `5432` *only* from `app-sg`).
* **Cost:** **`$0.00` (Free — built into AWS VPC)**.

---

## 1. Security Groups vs NACLs
* **Security Group:** Instance/ENI-level, **stateful**, allow-rules only (your primary day-to-day firewall!).
* **NACL:** Subnet-level, **stateless**, numbered allow + deny rules (optional extra coarse guardrail).

---

## 2. How Does It Work?
1. **Reference SG IDs, Not Hardcoded IPs:** Allowing `sg-app` on `db-sg:5432` automatically adapts as Auto Scaling adds/removes app instances!
2. **Egress Hygiene:** Default allows all outbound (`0.0.0.0/0`); tighten outbound rules for sensitive DB/isolated tiers.
3. **Never Leave Open in Prod:** Alert (via AWS Config / Security Hub) on `0.0.0.0/0` ingress for ports `22`, `3389`, `3306`, `5432`, or `6379`.

---

## 3. How It Is Used in Real-World Production Apps
* **Separate SG per Tier:** Never reuse one giant "allow-all-internal" SG across ALB, app, and DB tiers.

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
