# Progressive Delivery (Argo Rollouts — Canary & Blue-Green)

## Short Summary (TL;DR)
* **What it is:** Advanced Kubernetes deployment strategies (**Canary** and **Blue-Green**) using **Argo Rollouts**—replacing standard `Deployment`s when you need automated metric-driven traffic shifting and instant auto-rollback.
* **How it works:** An Argo `Rollout` shifts a small percentage of live traffic (`5%` $\rightarrow$ `20%` $\rightarrow$ `50%` $\rightarrow$ `100%`) via NGINX Ingress / ALB / Istio while querying **Prometheus/Datadog** error rates (`AnalysisTemplate`); if 5xx errors spike, it **automatically aborts and rolls back** to the old version!
* **Real-world production use:** High-traffic production APIs (`payments`, `checkout`, `voiceseek`) where releasing to 100% of users at once is too risky.
* **Cost:** **`$0.00` (100% Free & Open Source, CNCF Argo Project)**; runs as a lightweight controller inside Kubernetes alongside Argo CD.

---

## 1. What Is Progressive Delivery?
Standard Kubernetes `RollingUpdate` sends traffic to new Pods as soon as `/health` returns `200 OK`—it doesn't know if the new code throws `500`s on real user requests. **Progressive Delivery** tests new versions on a tiny slice of real traffic first and watches live metrics.

---

## 2. How Does It Work?
1. **Canary:** Routes `5%` of Ingress traffic to the new version for 5 minutes $\rightarrow$ checks Prometheus `5xx_rate < 1%` $\rightarrow$ promotes to `25%`, `50%`, `100%`.
2. **Blue-Green:** Spins up the full `Green` stack behind a `preview` URL for QA smoke tests, then flips the `active` Service instantaneously (keeping `Blue` warm for 1-second rollback).

---

## 3. How It Is Used in Real-World Production Apps
* **Argo CD + Argo Rollouts + Prometheus:** Argo CD syncs the `Rollout` manifest from Git, Argo Rollouts handles the Canary steps, and Prometheus acts as the automated quality gate.

---

## 4. What Is the Cost?
* **Argo Rollouts:** **`$0.00` (Free & Open Source)**.
