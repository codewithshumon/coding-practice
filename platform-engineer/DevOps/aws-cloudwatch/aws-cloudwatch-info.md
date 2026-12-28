# AWS CloudWatch (Logs, Metrics, Alarms, Insights & Dashboards)

## Short Summary (TL;DR)
* **What it is:** AWS's native observability platform collecting **metrics** (EC2, RDS, ALB, Lambda, EKS), **logs** (Log Groups), **alarms**, **dashboards**, and synthetic **canaries**.
* **How it works:** Services emit metrics/logs automatically (plus **CloudWatch Agent** for EC2 disk/RAM metrics and app logs); **Metric Alarms** evaluate thresholds and trigger **SNS**, Auto Scaling, or Slack/PagerDuty.
* **Real-world production use:** Alerting on ALB 5xx spikes, RDS CPU/connections/free storage, SQS queue age, querying JSON logs with **Logs Insights**, and tracking SLO burn.
* **Cost:** **Free tier:** 10 custom metrics, 10 alarms, 5 GB logs ingested/mo; **watch out:** CloudWatch Logs costs **`$0.50/GB` ingested** — always set **retention policies** (don't keep debug logs forever!).

---

## 1. Watch Out for CloudWatch Bill Surprises
By default, CloudWatch Log Groups have **Never Expire** retention, and noisy DEBUG logs at `$0.50/GB` ingestion can silently become your biggest observability bill.

---

## 2. How Does It Work?
1. **Default Missing Metric:** EC2 sends CPU/Net automatically—**NOT RAM or Disk usage!** Install the **CloudWatch Agent** (or Prometheus `node_exporter`) to track disk/memory.
2. **Logs Insights Query Example:**
   `fields @timestamp, @message | filter level="ERROR" | stats count() by bin(5m)`
3. **Retention Hygiene:** Explicitly set `retention_in_days = 14` or `30` in Terraform on every Log Group (archive compliance logs cheaply to S3!).
4. **CloudWatch vs Prometheus/Grafana:** Many EKS teams use **Prometheus + Grafana + Loki** to avoid high custom-metric/log bills while keeping CloudWatch alarms for RDS/ALB/SQS.

---

## 3. How It Is Used in Real-World Production Apps
* **Actionable Alarms Only:** Alarm on *symptoms* (ALB 5xx %, latency p99, RDS storage < 15%, SQS age) routed to SNS → Slack/PagerDuty.

---

## 4. What Is the Cost?
* **Logs ingestion:** `$0.50/GB` (cheaper Infrequent Access class: `$0.25/GB`).
* **Standard alarms:** `$0.10/alarm/month`.
