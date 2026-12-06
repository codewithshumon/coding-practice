# cert-manager (Automated TLS Certificates in Kubernetes)

## Short Summary (TL;DR)
* **What it is:** The CNCF open-source **Kubernetes certificate controller** that automatically requests, validates, installs, and **renews SSL/TLS certificates** (replacing manual `openssl` certs!).
* **How it works:** You define a `ClusterIssuer` (e.g., **Let's Encrypt** ACME HTTP-01 or DNS-01 via Route 53/Cloudflare) and add one annotation (`cert-manager.io/cluster-issuer: letsencrypt-prod`) to your `Ingress`; `cert-manager` automatically creates and renews the `api-tls-secret` Kubernetes `Secret`.
* **Real-world production use:** Powers zero-touch HTTPS across every `Ingress` in EKS/AKS/GKE (when using NGINX/Envoy Ingress instead of ACM) and internal mTLS PKI between microservices.
* **Cost:** **`$0.00` (100% Free & Open Source)** + **Let's Encrypt certificates are `$0.00` (Free)**!

---

## 1. What Is cert-manager?
**cert-manager** eliminates expired-SSL-certificate outages in Kubernetes by automating the entire X.509 certificate lifecycle.

---

## 2. How Does It Work?
1. **`ClusterIssuer`:** Configures Let's Encrypt (`staging` for testing, `prod` for real trusted certs).
2. **ACME Challenge:** Solves HTTP-01 (via NGINX Ingress) or DNS-01 (via Route 53/Cloudflare/Cloud DNS for wildcard `*.example.com` certs).
3. **Auto-Renewal:** Automatically renews certificates 30 days before expiry and updates `api-tls-secret` in place.

---

## 3. How It Is Used in Real-World Production Apps
* **Production NGINX Ingress + Let's Encrypt:** One annotation on `Ingress` automatically gives `https://api.example.com` a valid browser-trusted TLS cert with zero manual steps.

---

## 4. What Is the Cost?
* **cert-manager + Let's Encrypt:** **`$0.00` (Free)**.
