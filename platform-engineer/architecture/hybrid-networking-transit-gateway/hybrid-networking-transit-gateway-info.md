# Hybrid & Enterprise Networking (Hub-and-Spoke, Transit Gateway & PrivateLink)

## Short Summary (TL;DR)
* **What it is:** Enterprise multi-VPC, multi-account, and on-premises **network architecture** connecting `Shared-Services`, `Dev`, `Staging`, `Prod`, and corporate offices/data centers securely without overlapping IP conflicts or public internet exposure.
* **How it works:** Replaces messy N×N VPC peering meshes with a **Hub-and-Spoke** topology centered on **AWS Transit Gateway (TGW)** (or Azure Virtual WAN / GCP Shared VPC + NCC), **AWS PrivateLink** (exposing internal services across VPCs without opening entire networks!), and **Site-to-Site VPN / Direct Connect**.
* **Real-world production use:** Connects central CI/CD (`Jenkins` / `Argo CD` / `Vault` in `Shared-Services`) to isolated `dev`/`prod` VPCs, routes all outbound traffic through a central **Inspection VPC (Egress Firewall)**, and connects banks/hospitals over encrypted Direct Connect.
* **Cost:** **AWS Transit Gateway costs `$0.05/hour` (`~$36/mo`) per VPC attachment** + `$0.02/GB` data processed; **PrivateLink** costs `$0.01/hr` (`~$7.30/mo`) per AZ + `$0.01/GB`; **Direct Connect** starts around `~$200–$1,000+/mo` depending on 1G/10G port speed.

---

## 1. Why VPC Peering Breaks at Scale
With 3 VPCs, peering needs 3 links. With 20 VPCs (`N*(N-1)/2`), peering needs **190 links**! **Hub-and-Spoke (Transit Gateway)** gives every VPC 1 attachment into a central router—and enforces centralized firewall inspection and non-overlapping CIDRs (`10.10.0.0/16` Prod, `10.20.0.0/16` Staging, `10.30.0.0/16` Shared).

---

## 2. PrivateLink vs. Transit Gateway
* **Transit Gateway:** Connects whole VPCs/subnets (great for internal hub-and-spoke + on-prem VPN/Direct Connect).
* **AWS PrivateLink (VPC Endpoint Service):** Exposes **only 1 specific NLB/service** across accounts/VPCs *even if their VPC CIDRs overlap*—ideal for multi-tenant SaaS or sharing 1 internal API securely!
