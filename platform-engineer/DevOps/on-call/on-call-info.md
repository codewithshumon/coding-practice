# On-Call Engineering (Rotations, Alert Hygiene & Sustainability)

## Short Summary (TL;DR)
* **What it is:** A scheduled rotation ensuring someone is always reachable to respond rapidly to **urgent, user-impacting production incidents** outside normal working hours.
* **How it works:** Primary + secondary (escalation backup) engineers carry **PagerDuty / Opsgenie / Grafana OnCall** rotations (typically 1 week), receiving pages *only* for actionable, urgent symptoms with linked runbooks.
* **Real-world production use:** Maintaining fast response times (MTTA < 5–15 min) while **protecting engineer health and preventing burnout** through ruthless alert tuning and fair compensation/handoffs.
* **Cost:** **Grafana OnCall OSS / Alertmanager are `$0.00`**; PagerDuty starts ~$21+/user/month.

---

## 1. Golden Rules of Sustainable On-Call
1. **Every page MUST be urgent, actionable, and user-impacting.** If it can wait until 9 AM Monday, send a Slack message/ticket—never wake a human!
2. **Every page MUST link a runbook** explaining immediate triage & mitigation steps.
3. **Fix noisy alerts weekly:** Track pages-per-shift; if a single alert wakes engineers twice with no action needed, tune or delete it immediately!

---

## 2. How Does It Work?
1. **Healthy Rotation Design:** Minimum **5–6 engineers** per rotation (avoid burnout), clear primary/secondary escalation timeout (10–15 min), follow-the-sun for global teams.
2. **Clean Handoff Meeting:** Review the week's alerts, open incidents, silences, and follow-up tickets during a 15-minute handoff.
3. **Compensate & Respect Recovery:** Offer time-off-in-lieu or on-call stipends after rough nights.

---

## 3. How It Is Used in Real-World Production Apps
* **Target Health Metric:** `< 2` off-hours pages per week per engineer—high alert volume is a system bug, not a badge of honor!

---

## 4. What Is the Cost?
* **Grafana OnCall OSS:** **`$0.00`**; commercial SaaS per seat/mo.
