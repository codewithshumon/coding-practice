# Zero-Trust Architecture ("Never Trust, Always Verify")

## Short Summary (TL;DR)
* **What it is:** A modern security model assuming **the network is already compromised**—eliminating implicit trust based on being "inside the VPC" and requiring **explicit identity, device/workload verification, encryption, and least privilege** on every request.
* **How it works:** Replaces VPN-only flat networks and static passwords with **Short-Lived Identity Tokens** (OIDC / IRSA / Workload Identity / SPIFFE), **Strict Segmentation** (Kubernetes `NetworkPolicy`, Chained Security Groups), **End-to-End Encryption** (TLS 1.3 + mTLS), and **Identity-Aware Access** (Cloudflare Access / GCP IAP / AWS SSM).
* **Real-world production use:** Even if one Pod or staging server is breached, the attacker cannot move laterally (`NetworkPolicy` blocks east-west traffic), cannot read other secrets (scoped IRSA), and cannot sniff traffic (mTLS).
* **Cost:** Core Zero-Trust primitives (**K8s `NetworkPolicy`, IAM/OIDC, SSM Session Manager, Cloudflare Zero Trust up to 50 users, Cilium/Istio mTLS**) are **`$0.00` (Free)**.

---

## 1. 5 Pillars of Zero-Trust in Cloud & Kubernetes
1. **Strong Identity Everywhere:** Humans use SSO + MFA + PIM; CI/CD uses OIDC; Pods use IRSA / Workload Identity (zero static keys!).
2. **Micro-Segmentation:** Chained Security Groups (`ALB` $\rightarrow$ `ECS/EKS` $\rightarrow$ `RDS`) + Kubernetes `NetworkPolicy` (`default-deny` ingress).
3. **Encrypt Everything in Transit & Rest:** TLS 1.3 externally, mTLS internally, KMS CMKs on disks/DBs/backups.
4. **No Bastions / No Open SSH:** Use AWS SSM Session Manager, GCP IAP, or Cloudflare Tunnels instead of port `22`.
5. **Continuous Audit:** CloudTrail + GuardDuty + K8s Audit Logs streaming to immutable security storage.
