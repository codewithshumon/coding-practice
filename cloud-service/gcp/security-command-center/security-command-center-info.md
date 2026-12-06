# Google Security Command Center (SCC)

## Short Summary (TL;DR)
* **What it is:** GCP's centralized **Cloud Security Posture Management (CSPM) & threat detection** platform (the GCP equivalent of **AWS GuardDuty + Security Hub** / **Microsoft Defender for Cloud**).
* **How it works:** Continuously scans your GCP Organization/Projects for misconfigurations (public GCS buckets, open SSH firewalls, static SA keys) and analyzes Cloud Audit Logs, VPC Flow Logs, and GKE runtime events (**Event Threat Detection** & **Container Threat Detection**).
* **Real-world production use:** Alerts the security/on-call team via Pub/Sub $\rightarrow$ Slack/PagerDuty if a GKE container runs a crypto-miner, an IAM key is abused, or someone opens `0.0.0.0/0` in a firewall.
* **Cost:** **Standard Tier is `$0.00` (Free)** for basic posture checks & Security Health Analytics; **Premium / Enterprise Tier** bills per asset/GKE vCPU/usage (typically ~3–5% of GCP spend or per-vCPU pricing).

---

## 1. What Is Security Command Center?
**Security Command Center (SCC)** gives platform and security teams one central dashboard across all GCP Projects to catch misconfigurations and active threats early.

---

## 2. How Does It Work?
1. **Security Health Analytics:** Audits CIS benchmarks (public buckets, unencrypted Cloud SQL, MFA disabled, `0.0.0.0/0` firewall rules).
2. **Event Threat Detection & Container Threat Detection (Premium):** Watches Cloud Audit Logs and GKE node kernels for reverse shells, crypto-mining, and privilege escalation.

---

## 3. How It Is Used in Real-World Production Apps
* **Organization-Wide Guardrails:** Enabled at the GCP **Organization** level so every new `dev`/`staging`/`prod` Project is automatically monitored and alerts stream via Pub/Sub to SIEM/Slack.

---

## 4. What Is the Cost?
* **Standard Tier:** **`$0.00` (Free)** (basic vulnerability & misconfiguration findings).
* **Premium / Enterprise Tier:** Pay-as-you-go (based on GCP spend percentage or monitored vCPU/event volume—typically starts around `~$25–$100+/mo` for small prod orgs).
