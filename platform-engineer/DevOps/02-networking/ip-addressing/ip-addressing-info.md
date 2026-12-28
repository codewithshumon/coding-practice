# IP Addressing (IPv4, IPv6, Private vs Public IPs)

## Short Summary (TL;DR)
* **What it is:** Unique logical Layer 3 addresses identifying network interfaces so routers can forward packets across LANs, VPCs, and the public internet.
* **How it works:** **IPv4** uses 32 bits (`10.0.1.15`, ~4.3B addresses); **IPv6** uses 128 bits (`2001:db8::1`). **RFC 1918 private ranges** (`10.0.0.0/8`, `172.16.0.0/12`, `192.168.0.0/16`) stay non-routable on the internet.
* **Real-world production use:** Planning non-overlapping VPC/Kubernetes pod/service IP ranges for peering/VPNs, reserving static Elastic IPs for allowlists, and isolating databases on private IPs only.
* **Cost:** **IPv4 concepts are `$0.00`**; cloud providers like AWS now charge ~$0.005/hr (~$3.60/mo) per public IPv4 address.

---

## 1. What Is IP Addressing?
IP addresses tell routers *where* a packet came from and *where* it must go—enabling multi-network routing across the globe.

---

## 2. How Does It Work?
1. **Reserved Special Ranges:** `127.0.0.1` (`::1`) = loopback (localhost); `169.254.169.254` = cloud instance metadata service (IMDS); `0.0.0.0` = listen on all interfaces / default route (`0.0.0.0/0`).
2. **Private RFC 1918:** `10.x.x.x`, `172.16–31.x.x`, `192.168.x.x` (plus `100.64.0.0/10` CGNAT used by Tailscale/EKS secondary CIDRs).
3. **Ephemeral vs Static:** Cloud instances get dynamic private/public IPs unless pinned via Elastic IP / reserved static IP.

---

## 3. How It Is Used in Real-World Production Apps
* **Avoid CIDR Overlap:** Never give two VPCs that might later peer or connect via VPN the exact same `10.0.0.0/16` range.

---

## 4. What Is the Cost?
* **Private IPs & IPv6:** **`$0.00` (Free)**.
* **Public IPv4 (AWS):** **~$3.60/month per IP** (encouraging ALB consolidation and IPv6 adoption).
