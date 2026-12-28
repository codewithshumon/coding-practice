# OSI Model (7-Layer Networking Reference)

## Short Summary (TL;DR)
* **What it is:** The conceptual 7-layer framework explaining how data moves from an application down to physical bits on a wire and back up at the receiver.
* **How it works:** **L7 Application** (HTTP/DNS/TLS) → **L6 Presentation** → **L5 Session** → **L4 Transport** (TCP/UDP, ports) → **L3 Network** (IP, routing) → **L2 Data Link** (MAC, VLAN, ARP) → **L1 Physical** (cables/Wi-Fi).
* **Real-world production use:** Choosing between **L4 NLB** (raw TCP/UDP speed, static IPs) vs **L7 ALB/Ingress** (host/path routing, TLS termination, headers) and isolating faults layer by layer.
* **Cost:** **`$0.00` (Free — conceptual standard)**.

---

## 1. What Is the OSI Model?
DevOps engineers rarely memorize L5/L6 trivia, but constantly distinguish **L2 (ARP/MAC)**, **L3 (IP/CIDR/Routes)**, **L4 (TCP/UDP/Ports/NLB)**, and **L7 (HTTP/DNS/ALB/WAF)**.

---

## 2. How Does It Work?
1. **Encapsulation:** Outbound data wraps headers down the stack (HTTP → TCP segment → IP packet → Ethernet frame → bits); receiver unwraps upward.
2. **Real Mapping:** L3 = routers/VPC route tables/IPs; L4 = Security Groups/NLB/TCP resets; L7 = NGINX/ALB/Ingress/WAF/rate limiting.
3. **TCP/IP Model:** Practically groups L5–L7 into Application and L1–L2 into Network Access.

---

## 3. How It Is Used in Real-World Production Apps
* **Fast Triage:** Debug bottom-up (L1/L2 link → L3 ping/route → L4 port/TCP → L7 curl/HTTP status) to avoid chasing app code for a firewall drop.

---

## 4. What Is the Cost?
* **`$0.00` (Free — networking standard)**.
