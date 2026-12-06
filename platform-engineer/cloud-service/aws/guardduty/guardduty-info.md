# Amazon GuardDuty (Managed Threat Detection)

## Short Summary (TL;DR)
* **What it is:** AWS's intelligent, zero-agent **threat detection service**—continuously monitors your AWS accounts for compromised IAM credentials, crypto-mining, malicious IPs, and suspicious Kubernetes/EKS activity.
* **How it works:** Analyzes **CloudTrail**, **VPC Flow Logs**, **DNS Query Logs**, **EKS Audit Logs**, and **S3 Data Events** using threat intelligence and ML without slowing down your workloads or requiring agents.
* **Real-world production use:** Alerts the security/on-call team via EventBridge $\rightarrow$ Slack/PagerDuty within minutes if an IAM key is used from Tor/anomalous countries, an EC2/Pod mines Bitcoin, or someone runs `kubectl exec` suspiciously in `prod`.
* **Cost:** Pay-as-you-go based on **log volume analyzed** (CloudTrail: `$4` per million events; VPC Flow/DNS logs: `~$1/GB`; EKS Audit logs: `$0.50` per million events)—typically **`~$5–$30/month`** for small-to-medium accounts, with a **30-day free trial**.

---

## 1. What Is GuardDuty?
**Amazon GuardDuty** is your 24/7 automated AWS security analyst. Turning it on takes one click (or 5 lines of Terraform) and requires **no** sensors, sidecars, or network taps.

---

## 2. How Does It Work?
1. **Data Sources:** Automatically reads AWS internal streams of CloudTrail, VPC Flow Logs, Route 53 DNS logs, EKS Kubernetes Audit Logs, and optional Runtime Monitoring (eBPF).
2. **Findings (`Low` / `Medium` / `High`):** Generates structured JSON findings like:
   * `CryptoCurrency:EC2/BitcoinTool.B!DNS`
   * `UnauthorizedAccess:IAMUser/InstanceCredentialExfiltration.OutsideAWS` (stolen EC2/EKS IAM role token used from outside AWS!)
   * `Execution:Kubernetes/ExecInPod`
3. **Auto-Remediation:** Sends findings to **EventBridge** $\rightarrow$ Slack/PagerDuty or Lambda (e.g., auto-quarantine compromised EC2/IAM roles).

---

## 3. How It Is Used in Real-World Production Apps
* **Organization-Wide Security:** Enabled across **every** AWS account in Organizations, streaming all findings to the central `Security` account (**AWS Security Hub**).
* **EKS Protection:** Detects privilege escalations, anonymous `system:anonymous` API calls, and container escapes.

---

## 4. What Is the Cost?
* **30-Day Free Trial** on new accounts (shows exact estimated monthly cost in the console!).
* **CloudTrail Management Events:** `$4.00` per 1 million events.
* **VPC Flow & DNS Logs:** `~$1.00/GB` (first 500 GB/mo).
* **EKS Audit Logs:** `$0.50` per 1 million events.
