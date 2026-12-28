# Prometheus Alertmanager (Alert Routing, Grouping & Silencing)

## Short Summary (TL;DR)
* **What it is:** The companion alerting component to **Prometheus** that receives firing alerts and handles **deduplication, grouping, routing, throttling, silencing, and notifications**.
* **How it works:** Prometheus evaluates alerting rules and fires alerts to Alertmanager's API. Alertmanager groups related alerts into one concise notification, suppresses noisy child alerts via **inhibition rules**, and routes them to receivers (**Slack, PagerDuty, Opsgenie, Email, Webhooks**).
* **Real-world production use:** Preventing alert fatigue by routing `severity=critical` to on-call PagerDuty while sending `severity=warning` to a team Slack channel—with planned maintenance **silences**.
* **Cost:** **`$0.00` (Free & Open Source)**.

---

## 1. What Is Alertmanager?
Alertmanager separates *detecting* a problem (Prometheus) from *notifying* the right human cleanly—turning a flood of 50 pod alerts into a single actionable incident message.

---

## 2. How Does It Work?
1. **Grouping:** Combines multiple alerts sharing labels (e.g., `cluster`, `service`) into one notification.
2. **Inhibition:** Suppresses lower-severity alerts when a higher-severity root-cause alert is already firing (e.g., mute pod errors if the whole node is down).
3. **Routing Tree:** Matches alert labels in YAML (`route:`) to deliver alerts to the right team receiver (`Slack`, `PagerDuty`, `webhook`).
4. **Silences & HA:** Mute alerts temporarily during maintenance windows via UI/CLI; run Alertmanager in a 3-node gossip cluster for high availability.

---

## 3. How It Is Used in Real-World Production Apps
* **Actionable Alerting Stack:** Deployed via `kube-prometheus-stack` with routes split by `team` and `severity`, paired with runbook links in every alert annotation.

---

## 4. What Is the Cost?
* **Alertmanager:** **`$0.00` (Free & Open Source)**.
