# Routing Tables (Next Hops, Default Routes & Longest Prefix Match)

## Short Summary (TL;DR)
* **What it is:** The rule table inside every Linux host, router, and cloud subnet that decides **which interface or gateway** receives each outbound IP packet.
* **How it works:** Each row maps a destination CIDR prefix to a **next-hop target** (IGW, NAT Gateway, VPC Peering, Transit Gateway, local interface). Routers always choose the **most specific matching prefix** (longest prefix match).
* **Real-world production use:** Making a cloud subnet "public" (`0.0.0.0/0 → igw-xxx`) vs "private" (`0.0.0.0/0 → nat-xxx`), routing peering CIDRs, and debugging asymmetric routing or unreachable services.
* **Cost:** **`$0.00` (Free — built into OS & cloud VPCs)**.

---

## 1. What Are Routing Tables?
Without the right route, even perfect firewall rules and open ports will silently drop or blackhole traffic.

---

## 2. How Does It Work?
1. **Longest Prefix Match:** If routes exist for `0.0.0.0/0 → NAT`, `10.0.0.0/16 → local`, and `10.20.0.0/16 → pcx-peering`, a packet to `10.20.1.5` matches `10.20.0.0/16` (most specific).
2. **Linux Inspection:** `ip route show` displays host routes; `ip route get 8.8.8.8` shows the exact source IP, interface, and gateway Linux picks.
3. **Symmetric Return Paths:** Both forward and return routes must exist (e.g., forgetting the reverse route on a peered VPC causes silent timeouts).

---

## 3. How It Is Used in Real-World Production Apps
* **AZ-Resilient Private Routing:** Give *each* Availability Zone its own private route table pointing to the **NAT Gateway in that same AZ** to prevent cross-AZ data charges and blast radius.

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
