# VPN (Site-to-Site, Client VPN, WireGuard & Zero-Trust Mesh)

## Short Summary (TL;DR)
* **What it is:** A **Virtual Private Network** builds an encrypted tunnel over the public internet so remote engineers or branch offices can access private VPC/on-prem resources securely.
* **How it works:** Encapsulates and encrypts private IP packets using **WireGuard** (modern, fast, UDP) or **IPsec** (enterprise site-to-site standard) / **OpenVPN**.
* **Real-world production use:** Connecting corporate offices to AWS VPCs, giving developers secure access to private staging RDS/internal dashboards, and modern zero-trust alternatives like **Tailscale** or **AWS SSM**.
* **Cost:** **WireGuard & OpenVPN OSS are `$0.00` (Free)**; AWS Site-to-Site VPN costs **~$36/mo per connection**; Client VPN ~$72+/mo + user hours.

---

## 1. What Is a VPN?
A VPN lets private services stay off the public internet while still enabling authorized remote users and hybrid data centers to reach them safely.

---

## 2. How Does It Work?
1. **Types:** **Client-to-Site** (laptop → VPC) vs **Site-to-Site** (on-prem router ↔ AWS Virtual Private Gateway / Transit Gateway).
2. **Protocols:** **WireGuard** (minimal kernel code, blazing fast, simple key pairs), **IPsec** (IKEv2, BGP dynamic routing, standard for enterprise hardware), **OpenVPN** (TCP/UDP, mature).
3. **Split vs Full Tunnel:** Split-tunnel routes only corporate CIDRs (`10.0.0.0/16`) through the VPN so normal internet traffic stays fast.

---

## 3. How It Is Used in Real-World Production Apps
* **Modern Alternative:** Many DevOps teams replace clunky shared VPN concentrators with identity-aware **Tailscale/NetBird (WireGuard mesh)**, **Cloudflare Access**, or **AWS SSM**.

---

## 4. What Is the Cost?
* **WireGuard / OpenVPN (self-hosted):** **`$0.00`** (+ small EC2 cost).
* **AWS Site-to-Site VPN:** `~$0.05/hr` (~$36/mo/connection) + data transfer.
