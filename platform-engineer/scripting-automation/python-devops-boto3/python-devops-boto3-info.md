# Python for DevOps (`boto3`, Kubernetes SDK & Cloud Automation)

## Short Summary (TL;DR)
* **What it is:** Using **Python** (the #1 DevOps automation language) with cloud/K8s SDKs (**`boto3`** for AWS, `azure-sdk`, `google-cloud-*`, `kubernetes` client) to automate tasks that are too complex for Bash.
* **How it works:** Scripts run inside **AWS Lambda**, **EventBridge Cron**, **Kubernetes `CronJob`s**, or **CI pipelines**—calling cloud APIs with structured JSON, pagination, error retries, and Slack/PagerDuty webhooks.
* **Real-world production use:** FinOps auto-cleanup (finding unattached EBS volumes, idle Load Balancers, stopping `dev` RDS/ECS overnight), GuardDuty auto-remediation, Secrets Manager custom rotation, and Slack ChatOps bots.
* **Cost:** **Python & `boto3` are `$0.00` (Free)**; running automation inside AWS Lambda or K8s CronJobs typically costs **`$0`–`$2/month`**.

---

## 1. When to Use Python Instead of Bash
* Use **Bash** for <50-line CLI glue (`docker`, `kubectl`, `helm` pipelines).
* Use **Python** when you need complex JSON/API logic, loops across 10 AWS regions with pagination (`boto3` paginators), database queries, or unit-tested automation (`pytest`).

---

## 2. How It Is Used in Real-World Production Apps
* **Automated FinOps Sweeper:** A `boto3` Lambda runs nightly across all AWS regions, tags/alerts on unattached EBS volumes & unassociated Elastic IPs, and shuts down `env=dev` EC2/RDS outside working hours.
* **Production Best Practices:** Always use `uv` or pinned `venv` + `requirements.txt`, `boto3` **paginators** (never assume 1 API page returns all EC2/S3 items!), and `Config(retries={'mode': 'standard'})`.

---

## 3. What Is the Cost?
* **Python, `boto3`, `uv`, `pytest`:** **`$0.00` (Free & Open Source)**.
