# Linux & Kubernetes Network Debugging Toolkit (`dig`, `ss`, `tcpdump`, `curl`, `openssl`)

## Short Summary (TL;DR)
* **What it is:** The essential **command-line packet, socket, DNS, and TLS diagnostic toolkit** used during live production outages (`502/503/504`, DNS failures, TLS handshake errors, dropped connections).
* **How it works:** Isolates issues layer-by-layer (OSI Model): DNS (`dig`), TCP reachability (`nc -zv`), local sockets (`ss -tulpn`), TLS cert chains (`openssl s_client`), HTTP headers/timing (`curl -skv -w`), and live packets (`tcpdump`).
* **Real-world production use:** Diagnosing *"Why can't `node-api` connect to `RDS`?"* (Security Group vs DNS vs TLS vs app bug) inside an ephemeral `netshoot` debug Pod (`kubectl debug`) in <5 minutes!
* **Cost:** **`$0.00` (100% Free & Open Source)**; dramatically cuts incident MTTR.

---

## 1. Layer-by-Layer Outage Debugging Cheatsheet
1. **DNS (`dig`):** `dig +short api.example.com` or `dig @10.96.0.10 node-api.prod.svc.cluster.local` (tests CoreDNS).
2. **TCP Port Open (`nc`):** `nc -zv <rds-endpoint> 5432` (distinguishes firewall/SG block from DB auth failure!).
3. **Listening Sockets (`ss`):** `ss -tulpn` (replaces `netstat`—shows which process listens on which port + `TIME_WAIT` count).
4. **TLS Certificate (`openssl`):** `openssl s_client -connect api.example.com:443 -servername api.example.com </dev/null 2>/dev/null | openssl x509 -noout -dates -subject` (checks expiry & SANs).
5. **HTTP Timing & Headers (`curl`):** `curl -skv --resolve api.localtest.me:443:127.0.0.1 https://api.localtest.me/go` (verifies SNI, HTTP status, redirects, and TLS handshake).
6. **Packet Capture (`tcpdump`):** `tcpdump -i any port 5432 -nn` (proves whether SYN packets leave the Pod and whether replies return).
7. **Ephemeral K8s Debug Container (`kubectl debug`):** `kubectl debug -it <pod> -n prod --image=nicolaka/netshoot` (debugs distroless Pods without installing tools inside prod images!).
