# Load Balancers (L4 vs L7, Health Checks & Algorithms)

## Short Summary (TL;DR)
* **What it is:** A traffic distribution layer sitting in front of multiple backend servers/pods to achieve **high availability, horizontal scaling, and zero-downtime deployments**.
* **How it works:** Continuously probes backend **health checks**, removes failing targets automatically, and distributes healthy traffic using **round-robin, least-connections, or IP-hash** across **L4 (TCP/UDP)** or **L7 (HTTP/HTTPS)**.
* **Real-world production use:** AWS ALB/NLB, NGINX, HAProxy, Envoy, and Cloudflare Load Balancing—routing traffic across multi-AZ EC2 ASGs or Kubernetes Ingress/Gateway nodes.
* **Cost:** **HAProxy/NGINX/Envoy software is `$0.00` (Free)**; AWS ALB/NLB starts around **$16–$22/month** + LCU/NLCU usage.

---

## 1. What Is a Load Balancer?
A load balancer gives clients a single stable endpoint while seamlessly adding, draining, and replacing backend instances behind it.

---

## 2. How Does It Work?
1. **L4 vs L7:**
   * **L4 (TCP/UDP — NLB/HAProxy TCP):** Ultra-low latency, preserves client IP, supports static IPs & non-HTTP protocols (DBs, gRPC, MQTT).
   * **L7 (HTTP/HTTPS — ALB/NGINX/Envoy):** Terminates TLS, routes by hostname/path/headers, supports WAF, sticky cookies, and retries.
2. **Algorithms:** Round-robin (default), least connections (best for varied request times), weighted (canary splits), consistent hashing (cache locality).
3. **Graceful Draining:** Connection draining stops sending *new* requests while letting in-flight requests finish before terminating a backend.

---

## 3. How It Is Used in Real-World Production Apps
* **High Availability:** Always deploy load balancers spanning 2+ Availability Zones with separate `/healthz` (shallow) vs `/readyz` (dependency-aware) checks.

---

## 4. What Is the Cost?
* **OSS (NGINX/HAProxy/Envoy):** **`$0.00`** (+ VM/pod compute).
* **Managed AWS ALB:** `~$0.0225/hr` (~$16/mo base) + LCU charges.
