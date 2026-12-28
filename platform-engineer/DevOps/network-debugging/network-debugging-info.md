# Network Debugging (Layer-by-Layer Outage Checklist)

## Short Summary (TL;DR)
* **What it is:** A structured workflow to isolate timeouts, `Connection Refused`, `502`/`504` errors, DNS failures, and TLS handshake errors without random trial and error.
* **How it works:** Walk cleanly from **DNS → IP/Route → Firewall/SG/NACL → Port Listener (`ss`) → TLS Cert (`openssl`) → HTTP App (`curl`) → Packet Capture (`tcpdump`)**.
* **Real-world production use:** Solving VPC peering drops, broken K8s Services/NetworkPolicies, expired TLS certs, MTU blackholes, and intermittent packet loss during live production incidents.
* **Cost:** **`$0.00` (Free — standard Linux/K8s debug tools)**.

---

## 1. Why Network Debugging Needs Order
"Connection timed out" vs "Connection refused" immediately tells you different things: **timeout** = packets silently dropped (SG/NACL/route/dead host); **refused** = host reached you and actively sent `RST` (nothing listening on that port).

---

## 2. How Does It Work? (Step-by-Step)
1. **DNS Check:** `dig +short host` — right IP? internal vs public? stale TTL?
2. **Route & Reachability:** `ip route get <ip>`, `mtr -rw <ip>`, `nc -zv <ip> <port>` (timeout = firewall/route; refused = port closed).
3. **Target Listener:** On target host/pod, run `ss -tulnp | grep <port>` — bound to `0.0.0.0`? right port?
4. **TLS & HTTP:** `curl -vkI https://host` — SNI match, expired cert, `502` vs `504`?
5. **Cloud Flow & Packets:** Enable **VPC Flow Logs** for `REJECT` records, **AWS Reachability Analyzer** for SG/NACL/route proofs, or **`tcpdump`** / `nicolaka/netshoot` for packet truth.

---

## 3. How It Is Used in Real-World Production Apps
* **Kubernetes Shortcut:** Check `kubectl get endpointslices <svc>` — if empty, your Service selector labels don't match your Pods or readiness probes are failing.

---

## 4. What Is the Cost?
* **CLI Tools:** **`$0.00` (Free)**; VPC Flow Logs cost small CloudWatch/S3 ingestion fees.
