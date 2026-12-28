# Canary Releases (Progressive Delivery & Automated Analysis)

## Short Summary (TL;DR)
* **What it is:** A progressive rollout strategy that exposes a new version to a **tiny slice of live users first** (e.g., `5% → 25% → 50% → 100%`), monitoring real error rates and latency before promoting further.
* **How it works:** Traffic routers (ALB weighted Target Groups, NGINX, Envoy/Istio, Gateway API, **Argo Rollouts**, **Flagger**) split requests by weight or header; Prometheus checks abort and roll back automatically if SLOs degrade.
* **Real-world production use:** Catching subtle real-traffic bugs, latency regressions, and memory leaks while impacting at most 1–5% of users instead of 100%.
* **Cost:** **`$0.00` (OSS tools: Argo Rollouts / Flagger / Envoy)**.

---

## 1. Why Canary Releases Lower Risk
Staging never perfectly mirrors real production traffic patterns, payloads, and concurrency. Canary testing validates safely against real traffic with a tight blast radius.

---

## 2. How Does It Work?
1. **Rollout Progression:** Deploy v2 canary → shift **5%** traffic (bake 5 min, check 5xx rate < 0.5% & p99 latency) → **25%** → **50%** → **100%** (decommission v1).
2. **Automated Rollback:** Argo Rollouts `AnalysisTemplate` queries Prometheus/Datadog directly—if thresholds breach, it automatically shifts traffic back to `100% v1` at 3 AM with zero human lag!
3. **Canary vs Feature Flags:** Canary splits by *infra version*; **feature flags** (LaunchDarkly/Unleash/Flagsmith) decouple code deploy from *user-level* feature release.

---

## 3. How It Is Used in Real-World Production Apps
* **Standard Combo:** **Argo CD + Argo Rollouts + Prometheus** provides hands-free progressive delivery on Kubernetes.

---

## 4. What Is the Cost?
* **Argo Rollouts / Flagger:** **`$0.00` (Free & Open Source)**.
