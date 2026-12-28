# Blue-Green Deployments (Instant Traffic Cutover & Rollback)

## Short Summary (TL;DR)
* **What it is:** A zero-downtime deployment strategy that runs **two identical production environments**: **Blue** (current live version) and **Green** (new version)—switching 100% of user traffic only after Green passes all tests.
* **How it works:** Deploy new release to idle Green → run smoke tests against internal Green URL → flip Load Balancer / ALB Target Group / DNS / K8s Service selector from Blue → Green → keep Blue warm briefly for **instant 1-second rollback**.
* **Real-world production use:** High-confidence releases for APIs, monoliths, and cluster upgrades (e.g., ECS Blue/Green, AWS ALB weighted TG switch, Argo Rollouts) where partial mixed versions are undesirable.
* **Cost:** **2x compute temporarily** during the deploy window (scale down old Blue once Green proves healthy).

---

## 1. Blue-Green vs Canary
* **Blue-Green:** All-or-nothing instant flip (zero version mixing for users; brief 2x compute cost; instant rollback).
* **Canary:** Gradual % trickle (limits blast radius to 1–5% of users; cheaper compute).

---

## 2. How Does It Work?
1. **Steps:** Verify Green locally via test header/port → switch router/selector `blue → green` → watch error rate/latency for 10–30 min → tear down Blue (or revert selector instantly if errors spike!).
2. **Database Gotcha (CRITICAL!):** Both Blue and Green share the **same database** during rollback! Always use **expand-and-contract backward-compatible migrations**—never drop/rename a column in the same deploy.
3. **Sessions:** Store user sessions in Redis/JWTs (stateless) so flipping traffic never logs users out.

---

## 3. How It Is Used in Real-World Production Apps
* **Kubernetes:** Automate Blue-Green cleanly with **Argo Rollouts** (`strategy.blueGreen`) + pre-promotion smoke analysis Jobs.

---

## 4. What Is the Cost?
* **Strategy itself:** **`$0.00`** (+ brief 2x compute during cutover).
