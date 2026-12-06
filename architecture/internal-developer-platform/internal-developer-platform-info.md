# Internal Developer Platform (IDP & Backstage)

## Short Summary (TL;DR)
* **What it is:** A self-service **Internal Developer Platform (IDP)** built by **Staff / Platform Engineers** (commonly using **Spotify Backstage** or **Port**) that gives product developers **"Golden Paths"** to create, deploy, and observe services without filing DevOps Jira tickets.
* **How it works:** Instead of developers copying complex Dockerfiles, Helm charts, Terraform, and GitHub Actions YAML by hand, they pick a **Software Template** in Backstage (*"New Go/NestJS Microservice + RDS Postgres"*) $\rightarrow$ Backstage scaffolds the repo, CI/CD pipeline, Argo CD `Application`, Crossplane DB claim, and Grafana dashboard automatically—all compliant with company security & FinOps standards!
* **Real-world production use:** Eliminates DevOps bottlenecks as companies scale from 10 to 200+ engineers ("You build it, you run it" backed by paved golden roads).
* **Cost:** **Backstage (CNCF) is `$0.00` (Free & Open Source)** (requires ~1–2 Platform Engineers to maintain); SaaS IDP alternatives (**Port, Cortex, OpsLevel**) charge per developer seat.

---

## 1. Core Pillars of an IDP (Staff Platform Engineering)
1. **Service Catalog:** Single directory showing every microservice, owner team, Slack channel, repo, runbook, SLO status, and live Kubernetes/Argo CD health.
2. **Golden Path Scaffolder:** 1-click self-service templates enforcing non-root Dockerfiles, OTel tracing, Helm/Argo CD GitOps, and Kyverno policies out of the box.
3. **Self-Service Infrastructure:** Backed by **Crossplane** or Terraform Modules so devs safely request S3 buckets, Redis, or Postgres DBs via PRs.

---

## 2. What Is the Cost?
* **Backstage OSS:** **`$0.00` software license** (runs as a Node/React app on Kubernetes + Postgres).
