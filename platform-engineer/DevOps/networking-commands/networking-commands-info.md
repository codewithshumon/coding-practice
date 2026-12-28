# Linux Networking Commands (`ip`, `ss`, `dig`, `curl`, `tcpdump`)

## Short Summary (TL;DR)
* **What it is:** The built-in Linux CLI toolkit for inspecting network interfaces, routes, open sockets, DNS resolution, HTTP endpoints, latency, and live packets.
* **How it works:** Modern `iproute2` tools (**`ip`**, **`ss`**) replace legacy `ifconfig`/`netstat`; **`dig`/`resolvectl`** test DNS; **`curl`** tests L7 HTTP/TLS; **`ping`/`traceroute`/`mtr`** test reachability; **`tcpdump`** captures raw packets.
* **Real-world production use:** Pinpointing whether a service outage is DNS, routing, firewall drop, closed port, TLS mismatch, or application timeout in seconds.
* **Cost:** **`$0.00` (Free — built into / standard packages on Linux)**.

---

## 1. What Are Linux Networking Commands?
Every DevOps engineer relies on a handful of fast CLI commands to inspect Linux's TCP/IP stack directly from a server or debug container.

---

## 2. How Does It Work?
1. **Interfaces & Routes:** `ip addr` (IPs), `ip route` (default gateway & subnet routes), `ip link` (NIC up/down state).
2. **Ports & Sockets:** `ss -tulnp` (listening TCP/UDP sockets + owning PIDs).
3. **DNS & Reachability:** `dig +short api.example.com`, `mtr -rw 8.8.8.8` (combined ping + traceroute loss/latency), `nc -zv host 5432` (TCP port check).
4. **HTTP & Packet Capture:** `curl -vkI https://example.com` (headers + TLS handshake), `tcpdump -i eth0 port 443 -nn` (inspect real packets).

---

## 3. How It Is Used in Real-World Production Apps
* **Debug Container Trick:** In distroless/minimal K8s pods without tools, attach an ephemeral debug container (`kubectl debug -it <pod> --image=nicolaka/netshoot`).

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
