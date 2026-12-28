# Terraform Drift Detection (Catching Manual "ClickOps" Changes)

## Short Summary (TL;DR)
* **What it is:** Continuously comparing Terraform's desired code & state against live cloud resources to catch **unauthorized manual Console/CLI edits ("ClickOps")** or external controller changes.
* **How it works:** Scheduled CI jobs (e.g., nightly GitHub Action / HCP Terraform / **driftctl**) run `terraform plan -refresh-only` or **`plan -detailed-exitcode`** and alert Slack if exit code is `2`.
* **Real-world production use:** Catching someone manually opening `0.0.0.0/0` on a Security Group or deleting a tag during an incident—and reconciling cleanly via PR or revert.
* **Cost:** **`$0.00` (Free — scheduled CI job + `plan -detailed-exitcode`)**.

---

## 1. How Drift Happens
Even strict GitOps orgs experience emergency console hotfixes at 3 AM, AWS automatic upgrades, or autoscalers modifying counts. Unchecked drift turns your next `terraform apply` into an outage!

---

## 2. How Does It Work?
1. **Detect Daily:** Run read-only IAM role scheduled workflow: `terraform plan -detailed-exitcode -input=false -lock=false` → Exit `2` triggers a Slack/Jira ticket with the exact diff.
2. **Reconcile 2 Ways:**
   * **Revert unwanted ClickOps:** Run reviewed `terraform apply` to restore declared state.
   * **Accept valid manual change:** Update `.tf` code to match (or use `terraform apply -refresh-only` when appropriate) + add `ignore_changes` for externally managed attributes.
3. **Prevention:** Make human production AWS SSO roles **ReadOnly** by default; grant break-glass write only via audited temporary elevation.

---

## 3. How It Is Used in Real-World Production Apps
* **Shift-Right Guardrail:** Nightly drift pipelines across all prod stacks ensure IaC stays the true source of truth permanently.

---

## 4. What Is the Cost?
* **`$0.00` (Free — tiny CI runtime)**.
