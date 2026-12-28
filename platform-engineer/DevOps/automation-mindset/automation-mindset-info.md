# Automation Mindset (Eliminating Toil, Guardrails & Self-Service)

## Short Summary (TL;DR)
* **What it is:** The core DevOps/SRE habit of replacing manual, repetitive, error-prone operational work (**toil**) with reliable, version-controlled, self-service automation.
* **How it works:** Evaluate tasks by frequency × risk × manual effort: **document first → script simply → make idempotent → add guardrails/tests → trigger via CI/CD or GitOps**.
* **Real-world production use:** Turning multi-step wiki runbooks ("SSH in, edit nginx, restart") into PR-driven pipelines, self-service developer environments, and automated remediation.
* **Cost:** **`$0.00` (Free — cultural & engineering practice)**; ROI grows exponentially with team size.

---

## 1. What Is the Automation Mindset?
Google SRE defines **toil** as manual, repetitive, automatable, tactical work that scales linearly with growth—keeping toil below 50% lets engineers build durable systems instead of fighting fires.

---

## 2. How Does It Work?
1. **Rule of Three:** Run once manually to learn, twice carefully and write notes, **automate on the third time**.
2. **Don't Over-Automate Garbage:** Fix or simplify a broken manual process *before* automating it—otherwise you just break things faster.
3. **Safe Automation Guardrails:** Include dry-runs, rate limits/blast-radius caps, idempotency, observability, and easy rollback.

---

## 3. How It Is Used in Real-World Production Apps
* **Golden Paths:** Build reusable CI templates, Terraform modules, and Helm charts so developers ship safely without filing ops tickets.

---

## 4. What Is the Cost?
* **`$0.00` (Saves engineering hours & prevents outages)**.
