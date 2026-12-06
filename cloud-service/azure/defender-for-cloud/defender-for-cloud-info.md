# Microsoft Defender for Cloud

## Short Summary (TL;DR)
* **What it is:** Azure's **Cloud Security Posture Management (CSPM) & threat detection** platform (the Azure equivalent of **AWS GuardDuty + Security Hub + Inspector**).
* **How it works:** Free foundational CSPM continuously scores your Azure subscriptions (**Secure Score**) against CIS/SOC2 benchmarks; paid Defender plans monitor AKS runtime, ACR images, Key Vault, Blob Storage, and SQL/Postgres for active attacks.
* **Real-world production use:** Scans ACR images for CVEs, detects crypto-mining or container escapes inside AKS nodes, alerts on suspicious Key Vault/Storage access, and streams security alerts to Microsoft Sentinel / Slack.
* **Cost:** **Foundational CSPM (Secure Score + basic recommendations) is `$0.00` (Free!)**; paid plans bill per resource (**Defender for Containers/AKS: `~$6.87/vCore/mo`** or `~$7/node`, **Servers: `$5–$15/VM/mo`**, **Key Vault: `$0.02/10k` txns**).

---

## 1. What Is Defender for Cloud?
**Microsoft Defender for Cloud** combines compliance posture auditing (CSPM) with active runtime threat detection (CWPP) across Azure, AWS, and GCP.

---

## 2. How Does It Work?
1. **Foundational CSPM (Free):** Flags misconfigurations like public Blob containers, missing NSGs, unencrypted disks, or MFA disabled.
2. **Defender for Containers (AKS + ACR):** Deploys a lightweight eBPF sensor DaemonSet on AKS nodes, scans ACR images for CVEs, and alerts on malicious `kubectl exec` or privilege escalation.
3. **Defender for Databases / Storage / Key Vault:** Detects SQL injection attempts, anomalous data exfiltration, or brute-force secret reads.

---

## 3. How It Is Used in Real-World Production Apps
* **Production Security Baseline:** Enable **Foundational CSPM** on all subscriptions (`$0`), and turn on **Defender for Containers + Key Vault + Storage** on `prod` subscriptions.

---

## 4. What Is the Cost?
* **Foundational CSPM:** **`$0.00` (Free)**.
* **Defender for Containers (AKS):** `~$6.87` per vCore/month (includes ACR image scanning).
* **Defender for Servers:** Plan 1 = `$5/VM/mo`, Plan 2 = `$15/VM/mo`.
* **Defender for Storage:** `$10/storage account/mo` (or per-GB malware scanning).
* **30-Day Free Trial** on all paid Defender plans.
