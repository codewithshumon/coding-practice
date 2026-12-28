# NAT (Network Address Translation, SNAT, DNAT & Cloud Gateways)

## Short Summary (TL;DR)
* **What it is:** **Network Address Translation** rewrites IP addresses/ports in packet headers so multiple private-subnet hosts can access the internet securely without public IPv4 addresses.
* **How it works:** **SNAT / PAT** translates outbound private source IPs to one shared public IP and tracks flows in a translation table; **DNAT** (port forwarding) maps an inbound public IP:port to an internal host.
* **Real-world production use:** Letting private EC2/EKS nodes pull OS updates, Docker images, and call external APIs via **AWS NAT Gateway** while blocking unsolicited inbound internet traffic.
* **Cost:** **Linux `iptables`/`nftables` NAT is `$0.00`**; **AWS NAT Gateway costs ~$32.85/mo per AZ** + `$0.045/GB` data processed!

---

## 1. What Is NAT?
NAT conserves scarce public IPv4 addresses and enforces one-way outbound-only egress for private workloads.

---

## 2. How Does It Work?
1. **Outbound Flow (SNAT):** Private pod `10.0.2.15:52341` → NAT Gateway replaces source with `52.1.2.3:41002` → reply returns to `52.1.2.3:41002` → NAT translates back to `10.0.2.15:52341`.
2. **Inbound Flow (DNAT):** Used in home routers and Kubernetes `NodePort`/`Service` kube-proxy rules to redirect destination IPs to pods.
3. **Egress Allowlisting:** All private outbound traffic shares the NAT Gateway's static Elastic IP—perfect when partner APIs require IP allowlisting.

---

## 3. How It Is Used in Real-World Production Apps
* **Cut AWS NAT Bills:** Add **free S3 & DynamoDB VPC Gateway Endpoints** so heavy image/backup traffic bypasses NAT Gateway `$0.045/GB` processing charges.

---

## 4. What Is the Cost?
* **Self-managed NAT / Linux `nftables`:** **`$0.00`** (VM cost only).
* **AWS NAT Gateway:** `~$0.045/hr` (~$33/mo/AZ) + `$0.045/GB`.
