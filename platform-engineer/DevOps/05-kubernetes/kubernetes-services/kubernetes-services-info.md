# Kubernetes Services (`ClusterIP`, `NodePort`, `LoadBalancer` & DNS)

## Short Summary (TL;DR)
* **What it is:** A stable virtual IP and internal DNS name (`svc.ns.svc.cluster.local`) that load-balances traffic across a dynamic set of ephemeral Pods matching a label selector.
* **How it works:** **EndpointSlices** track ready Pod IPs; `kube-proxy` (iptables/IPVS) or **Cilium eBPF** routes requests transparently to healthy Pods only.
* **Real-world production use:** Internal microservice discovery (`ClusterIP`), exposing clusters via cloud NLBs/ALBs (`LoadBalancer`), and DNS-only headless discovery for StatefulSets (`clusterIP: None`).
* **Cost:** **`ClusterIP`/`NodePort` are `$0.00`**; each `LoadBalancer` Service provisions a cloud LB (~$16–$22/mo — consolidate behind one Ingress/Gateway!).

---

## 1. What Is a Kubernetes Service?
Pod IPs change on every restart or scale event. A Service decouples callers from ephemeral Pod IPs permanently.

---

## 2. How Does It Work?
1. **4 Service Types:**
   * **`ClusterIP` (default):** Internal cluster-only IP & DNS.
   * **`NodePort`:** Opens port `30000–32767` on every node.
   * **`LoadBalancer`:** Provisions a cloud NLB/ALB (use sparingly!).
   * **`ExternalName`:** CNAME alias to an external DNS host (e.g., RDS).
2. **Port Mapping:** `port` (Service port) → `targetPort` (container listening port).
3. **Debug Empty Traffic:** Run `kubectl get endpointslices -l kubernetes.io/service-name=<svc>` — empty means selector mismatch or failing readinessProbe!

---

## 3. How It Is Used in Real-World Production Apps
* **Internal East-West:** Keep 99% of microservices as `ClusterIP` and expose external HTTP traffic through **Ingress** or **Gateway API**.

---

## 4. What Is the Cost?
* **`ClusterIP`:** **`$0.00`**.
* **`LoadBalancer`:** Cloud LB hourly fee per Service.
