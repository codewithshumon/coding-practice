# Networking Fundamentals (OSI, TCP/UDP, CIDR, DNS, TLS & Debugging)

## Short Summary (TL;DR)
* **What it is:** The core networking concepts and CLI diagnostics every DevOps engineer uses to connect services, secure traffic, design cloud VPCs, and debug connectivity issues.
* **How it works:** Traffic flows across the **OSI model** using **IP/CIDR subnets**, **routing tables**, **NAT**, **DNS**, **TCP/UDP sockets & ports**, and encrypted **HTTP/HTTPS (TLS certificates)**—protected by **firewalls**, **VPNs**, **load balancers**, **reverse proxies**, and **CDNs**.
* **Real-world production use:** Designing public/private VPC subnets, terminating TLS at ALBs/NGINX/Ingress, debugging timeouts/502s/DNS failures with `curl`, `dig`, `ss`, and `netstat`.
* **Cost:** **Protocols and CLI debugging tools are `$0.00` (Free)**; cloud NAT Gateways, VPNs, Load Balancers, and CDNs are billed by usage/hours.

---

## 1. What Are Networking Fundamentals?
Every outage in distributed systems eventually touches the network—understanding packets, ports, routing, DNS, and TLS lets you isolate issues in minutes instead of guessing.

---

## 2. How Does It Work?
1. **Layers & Transport:** **OSI Model** (focus on L3 IP, L4 TCP/UDP, L7 HTTP/DNS/TLS). **TCP** guarantees ordered delivery (HTTP, SSH, SQL); **UDP** is low-latency connectionless (DNS, QUIC/HTTP3, streaming).
2. **Addressing & Routing:** **IPv4/IPv6**, **Subnets & CIDR** (e.g., `/16` VPC split into `/24` subnets), **VPC basics**, **routing tables**, and **NAT** (outbound internet access for private subnets).
3. **Name Resolution & Web:** **DNS** (`A`, `AAAA`, `CNAME`, `TXT`, TTL, recursive vs authoritative), **HTTP/HTTPS**, **ports & sockets**, and **TLS certificates** (CA chain, expiration, SNI, mTLS).
4. **Traffic & Security:** **Load balancers** (L4/L7), **reverse proxies**, **firewalls** (stateful SGs vs stateless NACLs/`iptables`/`ufw`), **VPNs** (WireGuard/IPsec), and **CDNs** (edge caching & latency reduction).
5. **CLI Debugging:** `curl -v` (HTTP/TLS), `dig` (DNS), `ss -tulnp` / `netstat` (listening ports & sockets), plus measuring **latency** (RTT) vs **bandwidth** (throughput).

---

## 3. How It Is Used in Real-World Production Apps
* **Network Debugging Playbook:** Check DNS (`dig`) → Check route/firewall/SG → Check port listener (`ss -tulnp`) → Check TLS/HTTP response (`curl -vkI`).

---

## 4. What Is the Cost?
* **All standard protocols & CLI tools (`curl`, `dig`, `ss`, `netstat`, `tcpdump`):** **`$0.00` (Free)**.
* **Managed Cloud Networking (NAT Gateway, ALB, CDN, VPN):** Billed per hour + GB processed.
