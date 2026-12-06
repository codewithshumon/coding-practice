# AWS CloudWatch (Logs, Metrics & Alarms)

## Short Summary (TL;DR)
* **What it is:** AWS's native **monitoring, logging, and alerting** service—collects metrics (EC2/RDS/ALB/EKS CPU, 5xx errors, billing), stores logs (EKS control plane, Lambda, VPC Flow Logs), and fires **Alarms** to SNS/Slack/PagerDuty.
* **How it works:** AWS services push metrics & logs automatically to CloudWatch; **CloudWatch Alarms** watch thresholds (e.g., `ALB 5XX > 10 for 2 minutes`) and trigger Auto Scaling or PagerDuty notifications.
* **Real-world production use:** Acts as the foundational AWS infrastructure monitor (billing alarms, RDS CPU/storage alerts, ALB 5xx alerts, EKS control-plane audit logs), often paired with **Prometheus + Grafana + Loki** for deep app/Kubernetes observability.
* **Cost:** Basic AWS service metrics are free, **but Log Ingestion (`$0.50/GB`) + Custom Metrics (`$0.30/metric/mo`) + Container Insights can become surprisingly expensive** if you don't set log retention policies and filter noisy debug logs!

---

## 1. What Is CloudWatch?
**Amazon CloudWatch** is AWS's built-in observability suite made up of:
* **CloudWatch Metrics:** Time-series numbers (CPU %, ALB `HTTPCode_Target_5XX_Count`, RDS `FreeStorageSpace`).
* **CloudWatch Logs:** Centralized log groups with **Logs Insights** (SQL-like log search).
* **CloudWatch Alarms:** Threshold/anomaly rules that send alerts (SNS $\rightarrow$ Slack/PagerDuty/Email) or trigger Auto Scaling.

---

## 2. How Does It Work?
1. **Collection:** AWS services (ALB, RDS, Lambda, EKS control plane) emit metrics and logs directly; EC2/EKS worker nodes use the CloudWatch Agent or Fluent Bit.
2. **Retention & Searching:** Logs land in **Log Groups** (set retention to 14–30 days—default is **Never Expire**, which wastes money forever!).
3. **Alerting:** Alarms evaluate metrics every 1–5 minutes and transition between `OK`, `ALARM`, and `INSUFFICIENT_DATA`.

---

## 3. How It Is Used in Real-World Production Apps
* **Mandatory AWS Billing Alarm:** Every production/personal AWS account sets a CloudWatch Billing Alarm in `us-east-1` (e.g., alert if estimated monthly bill > `$20` or `$500`).
* **Critical Infrastructure Alarms:** RDS `FreeStorageSpace < 10 GB`, ALB `5XX > 1%`, NAT Gateway `PacketsDropCount`, and EKS `apiserver` audit logs.
* **Hybrid Observability Tip:** Many Senior DevOps teams use **CloudWatch** for AWS-managed resources (ALB/RDS/Lambda/Billing) and **Prometheus + Grafana + Loki** inside EKS (much cheaper at high Pod/log volume!).

---

## 4. What Is the Cost?
* **Basic AWS Metrics (5-min intervals):** **`$0.00` (Free)**.
* **Log Ingestion:** **`$0.50/GB`** ingested + **`$0.03/GB-month`** stored. *(Watch out: verbose EKS Pod debug logs or Container Insights can easily cost `$100+/mo`!)*
* **Alarms:** `$0.10/month` per standard alarm (first 10 alarms free).
* **Custom Metrics:** `$0.30/metric/month` (first 10,000).
* **Dashboards:** `$3.00/dashboard/month` (first 3 free).

**Free Tier (Always Free):** 10 custom metrics, 10 alarms, 5 GB log ingestion + 5 GB log archiving, and 3 dashboards/month.
