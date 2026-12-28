# Uptime Checks (Synthetic Monitoring, Multi-Region Probes & SSL Expiry)

## Short Summary (TL;DR)
* **What it is:** **Black-box external probes** that continuously ping your live endpoints from **multiple global regions**—testing DNS, TCP, TLS cert validity, HTTP status codes, and critical login/API flows even when real traffic is zero.
* **How it works:** Tools like **Prometheus Blackbox Exporter**, **Uptime Kuma**, **Route 53 Health Checks**, **CloudWatch Synthetics**, or **BetterStack** probe every 30–60s and alert if 2+ regions fail consecutively (prevents single-ISP false alarms!).
* **Real-world production use:** Catching DNS expiration, expired TLS certificates, dead CDNs/ALBs, and broken checkout flows **before customers tweet about it**.
* **Cost:** **Uptime Kuma & Blackbox Exporter are `$0.00` (OSS)**; Route 53 checks `$0.50–$0.75/month` each; BetterStack/UptimeRobot have free tiers.

---

## 1. Synthetic Checks vs Real-User Metrics
Internal pod metrics look completely green when your **domain expired**, **CloudFront broke**, or **Route 53 misrouted DNS**! External black-box uptime checks catch edge/DNS/TLS outages that internal monitors cannot see.

---

## 2. How Does It Work?
1. **Check Levels:**
   * **Ping / HTTP:** `GET /healthz` returns `200` + contains expected JSON substring (`"ok":true`) in `< 1s`.
   * **TLS & Domain Expiry:** Alert at **14 days** and **7 days** before cert/domain expiration!
   * **Scripted User Journey (Playwright/k6):** Verify real login → query → API response every 5 min.
2. **Quorum Consensus:** Require failure from **≥ 2 probe locations** before paging on-call.

---

## 3. How It Is Used in Real-World Production Apps
* **Deep vs Shallow Check:** Expose `/healthz` (shallow uptime) + `/readyz` (DB/Redis connectivity) so external checks catch total app/DB outages immediately.

---

## 4. What Is the Cost?
* **Uptime Kuma / Blackbox Exporter:** **`$0.00`**; Route 53 Health Checks: `$0.50/check/mo`.
