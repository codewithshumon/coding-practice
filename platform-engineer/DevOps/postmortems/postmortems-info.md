# Blameless Postmortems (Root Cause, Timeline & Action Items)

## Short Summary (TL;DR)
* **What it is:** A structured, **blameless** written review produced after every significant incident (SEV1/SEV2 or near-miss) capturing *what happened, why the system allowed it, and how to prevent recurrence*.
* **How it works:** Focuses on **systemic flaws, missing guardrails, and tooling gaps**—never blaming an individual human ("Bob ran `rm`"). Includes summary, user impact, UTC timeline, contributing factors, what went well/poorly, and **owned, dated action items**.
* **Real-world production use:** Turning expensive outages into permanent institutional learning so teams never suffer the exact same outage twice—creating a psychologically safe engineering culture.
* **Cost:** **`$0.00` (Free — Markdown/Confluence/Notion template)**.

---

## 1. Why "Blameless" Is Practical (Not Just Nice!)
If engineers fear getting punished for mistakes, they hide errors, delay escalating outages, and skip root-cause clues. Blameless reviews ask: **"Why was it even *possible* for one typo to wipe prod?"**

---

## 2. How Does It Work? (Standard Sections)
1. **Header & Impact:** Date, Severity, Duration, TTD (time to detect), TTM (time to mitigate), exact customer impact.
2. **UTC Timeline:** Objective chronological events (alert fired → deploy spotted → rollback started → metrics green).
3. **Contributing Factors (5 Whys):** Avoid single shallow "root cause"—capture technical + process + alert gaps.
4. **Action Items (CRITICAL!):** Every item MUST have **1 named owner, Jira/issue link, priority (`P0/P1`), and due date**—otherwise postmortems become useless shelfware!

---

## 3. How It Is Used in Real-World Production Apps
* **Monthly Review:** Share top postmortems org-wide in a short learning meeting so other teams catch the same blind spot *before* it hits them.

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
