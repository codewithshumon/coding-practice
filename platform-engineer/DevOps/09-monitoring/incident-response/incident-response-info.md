# Incident Response (Roles, Severity Levels & Mitigation-First Triage)

## Short Summary (TL;DR)
* **What it is:** The calm, structured playbook teams execute when a production outage strikes—minimizing downtime (**MTTR**), avoiding chaotic duplicate work, and communicating clearly with stakeholders.
* **How it works:** Declare severity (`SEV1–SEV4`), spin up a dedicated channel/bridge, assign **Incident Commander (IC)**, **Ops/Tech Lead**, and **Comms Lead**, **mitigate first** (rollback/failover/scale), verify recovery, then schedule a **postmortem**.
* **Real-world production use:** Preventing 12 engineers from shouting over each other in Slack, keeping status pages/executives updated every 15–30 minutes, and capturing exact UTC timelines as events unfold.
* **Cost:** **`$0.00` (OSS playbooks / Slack bots)**; incident platforms (`incident.io`, Rootly, FireHydrant) offer free/paid tiers.

---

## 1. Severity Levels (Keep Simple!)
* **SEV1 (Critical):** Major outage / data loss / checkout down for many users → all-hands immediate IC + exec/status page updates every 15–30m.
* **SEV2 (High):** Severe degradation / partial feature outage → on-call + backup.
* **SEV3 (Moderate):** Minor impact / workaround exists → business hours fix.
* **SEV4 (Low):** Cosmetic / non-urgent ticket.

---

## 2. How Does It Work?
1. **Incident Commander (IC):** Coordinates roles, time-boxes hypotheses, keeps focus on mitigation—**IC does NOT dive into SSH/debugging!**
2. **Comms Lead:** Posts regular calm status updates (internal Slack + public Statuspage) so responders aren't interrupted by "ETA?" pings.
3. **Mitigate First, Root-Cause Later:** Check *what changed recently* (deploys, flags, configs, upstream cloud status) → **rollback/toggle flag/failover** immediately!

---

## 3. How It Is Used in Real-World Production Apps
* **Practice With GameDays:** Run fake tabletop incident drills quarterly so engineers already know the workflow before a real SEV1 hits.

---

## 4. What Is the Cost?
* **Process:** **`$0.00` (Free)**.
