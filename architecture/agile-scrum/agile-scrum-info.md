# Agile & Scrum (Engineering Delivery & Incident Workflows)

## Short Summary (TL;DR)
* **What it is:** An iterative **software delivery framework**—breaking large products into small, shippable increments delivered in fixed **Sprints** (1–2 weeks) with continuous feedback and retrospectives.
* **How it works:** Product **Backlog** (prioritized User Stories + Acceptance Criteria) $\rightarrow$ **Sprint Planning** $\rightarrow$ **Daily Standups** (15 min blockers) $\rightarrow$ **Sprint Review** (demo to stakeholders) $\rightarrow$ **Retrospective** (process improvements), tracked in Jira / Linear / Azure Boards.
* **Real-world production use:** Aligns Backend, Frontend, QA, and DevOps/SRE around Definition of Done (DoD = PR reviewed + tests passing + deployed to `staging` + monitoring/alerts in place), plus **Blameless Post-Mortems** after production incidents.
* **Cost:** **Methodology is `$0.00` (Free)**; tracking tools like **Jira / Linear / GitHub Projects** have free tiers (up to 10 users on Jira Free, unlimited on GitHub Projects) and paid plans (`~$8–$16/user/mo`).

---

## 1. What Are Agile & Scrum?
* **Agile:** Mindset valuing working software, rapid iteration, and responding to change over rigid upfront plans.
* **Scrum:** Concrete process with **Product Owner** (what to build), **Scrum Master / Eng Lead** (removes blockers), and **Dev/DevOps Team** (how to build & ship).

---

## 2. How Does It Work in DevOps Teams?
1. **Definition of Done (DoD):** Code is not "done" on `localhost`—it is done only when tests pass, Docker/Helm builds cleanly, and it runs verified in `staging`/`prod`.
2. **DORA Metrics:** High-performing Scrum + DevOps teams track **Deployment Frequency**, **Lead Time for Changes**, **Change Failure Rate**, and **MTTR**.

---

## 3. How It Is Used in Real-World Production Apps
* **2-Week Sprints + Continuous Delivery:** Features ship incrementally behind feature flags without waiting for massive quarterly releases.

---

## 4. What Is the Cost?
* **GitHub Projects:** **`$0.00` (Free)**.
* **Jira / Linear / ClickUp:** Free for small teams (up to 10 users); paid `$8–$16/user/month`.
