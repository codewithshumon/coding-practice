# Firewalls (Stateful vs Stateless, `ufw`, `nftables`, SGs & NACLs)

## Short Summary (TL;DR)
* **What it is:** Packet-filtering controls that allow or deny network traffic by IP/CIDR, protocol, and port to enforce **least-privilege network access**.
* **How it works:** **Stateful firewalls** (AWS Security Groups, `ufw`/conntrack) remember established connections and auto-allow return traffic; **stateless firewalls** (AWS NACLs) evaluate inbound and outbound rules independently.
* **Real-world production use:** Combining cloud Security Groups (SG-to-SG chaining), host firewalls (`ufw`/`nftables`), WAFs for L7 attacks, and Kubernetes **NetworkPolicies** for defense in depth.
* **Cost:** **Host firewalls, SGs, NACLs, and K8s NetworkPolicies are `$0.00` (Free)**; managed cloud Network Firewalls/WAFs charge extra.

---

## 1. What Are Firewalls?
Firewalls define the exact paths allowed between the internet, load balancers, apps, and databases—defaulting to **deny all** and allowing only explicitly required flows.

---

## 2. How Does It Work?
1. **Host Firewalls:** `ufw allow 443/tcp` (simple Ubuntu wrapper) backed by **`nftables`** (successor to legacy `iptables`).
2. **Cloud SGs vs NACLs:** Security Groups attach to ENIs/instances (stateful, allow rules only); NACLs wrap subnets (stateless, numbered allow + deny rules, require ephemeral return ports `1024–65535`).
3. **Rule Hygiene:** Never leave `22` or `5432` open to `0.0.0.0/0` in production—reference source Security Group IDs (e.g., DB allows `5432` *only* from `app-sg`).

---

## 3. How It Is Used in Real-World Production Apps
* **Defense in Depth:** Internet → WAF → ALB SG → App SG → DB SG (plus K8s NetworkPolicy inside clusters to block lateral movement).

---

## 4. What Is the Cost?
* **`ufw`, `nftables`, Security Groups, NACLs:** **`$0.00` (Free)**.
