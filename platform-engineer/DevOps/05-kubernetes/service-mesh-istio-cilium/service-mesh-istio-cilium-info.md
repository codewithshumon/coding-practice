# Service Mesh (`Istio` & `Cilium` eBPF)

## Short Summary (TL;DR)
* **What they are:** Infrastructure layers for Kubernetes that manage **Pod-to-Pod security, observability, and traffic control** automatically without changing application code—primarily **Cilium (eBPF CNI + Mesh)** and **Istio (Envoy / Ambient Mesh)**.
* **How they work:** Intercept Pod network traffic (either via Envoy sidecars/ambient ztunnel in **Istio**, or directly in the Linux kernel via **eBPF** in **Cilium**) to enforce **automatic zero-trust mTLS**, L7 authorization (`node-api` can call `python-api`, `frontend` cannot), **retries/timeouts/circuit-breaking**, and golden-signal service maps (**Hubble / Kiali**).
* **Real-world production use:** Mandatory in fintech/healthcare/enterprise Kubernetes for **zero-trust mTLS encryption between every Pod**, fine-grained Canary traffic shifting (`95%` v1 / `5%` v2), and eBPF-level network visibility.
* **Cost:** **Istio & Cilium OSS are `$0.00` (100% Free & Open Source, CNCF Graduated)**; Istio sidecars add ~5–15% CPU/RAM overhead (solved by **Istio Ambient Mode** or **Cilium eBPF**!).

---

## 1. Istio vs. Cilium (Modern Staff Choice)
* **Cilium (eBPF):** Replaces `kube-proxy` + CNI (`kindnet`/`Calico`) right in the Linux kernel—ultra-fast L3/L4/L7 `NetworkPolicy`, WireGuard/mTLS encryption, Gateway API, and **Hubble** live flow UI with minimal RAM.
* **Istio (Sidecar or Ambient Mesh):** Richest L7 traffic management (fault injection, header-based routing, shadow/mirror traffic, strict SPIFFE mTLS).

---

## 2. How It Is Used in Real-World Production Apps
* **Zero-Trust Microservices:** Enforces `PeerAuthentication: STRICT` (rejects any unencrypted Pod-to-Pod HTTP traffic) + `AuthorizationPolicy` (explicitly whitelisting which ServiceAccounts can call which HTTP paths).

---

## 3. What Is the Cost?
* **Istio / Cilium / Linkerd OSS:** **`$0.00` (Free)**.
