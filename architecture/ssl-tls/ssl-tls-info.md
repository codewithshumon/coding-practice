# SSL / TLS (Transport Layer Security & HTTPS)

## Short Summary (TL;DR)
* **What it is:** The cryptographic protocol that provides **encryption in transit**, **integrity** (no tampering), and **server/client identity verification** (via X.509 certificates) for HTTPS, PostgreSQL (`sslmode=require`), Redis (`rediss://`), and Kubernetes APIs.
* **How it works:** During the **TLS 1.3 handshake** (~1 round-trip), client and server verify the X.509 certificate chain (signed by a trusted CA like Let's Encrypt or AWS ACM), negotiate ephemeral session keys (ECDHE), and encrypt all subsequent HTTP/TCP traffic with AES-GCM/ChaCha20.
* **Real-world production use:** **TLS Termination** at the edge (CloudFront / ALB / NGINX Ingress with ACM or `cert-manager`), **mTLS** (mutual TLS) between internal microservices/service meshes, and encrypted DB/cache connections (`RDS` + `rediss://`).
* **Cost:** **TLS protocol, Let's Encrypt, `cert-manager`, and AWS ACM public certs are `$0.00` (100% Free!)**—manual paid EV/OV certificates are largely obsolete for modern web apps.

---

## 1. What Is SSL / TLS?
**TLS** (modern successor to deprecated SSL v2/v3) ensures nobody on public Wi-Fi, ISPs, or compromised networks can eavesdrop on or modify passwords, JWTs, or API payloads.

---

## 2. How Does It Work?
1. **TLS Termination at the Edge:** ALB or NGINX Ingress decrypts external `HTTPS:443` traffic using `api-tls-secret` / ACM and forwards internally—simplifying cert management.
2. **End-to-End TLS & mTLS:** In regulated environments (PCI/HIPAA/Zero-Trust), traffic stays encrypted even *inside* the VPC (Pod $\leftrightarrow$ Pod via Istio/Linkerd mTLS, and Pod $\leftrightarrow$ RDS/Redis via TLS).
3. **TLS 1.2 / 1.3 Only:** Disable legacy TLS 1.0/1.1 and enforce **HSTS** (`Strict-Transport-Security`) + `ssl-redirect: "true"`.

---

## 3. How It Is Used in Real-World Production Apps
* **Zero-Touch Auto-Renewal:** Never create manual 1-year `openssl` certs in production—use **AWS ACM** (on ALB/CloudFront) or **cert-manager + Let's Encrypt** (on Kubernetes NGINX Ingress) so certs auto-renew forever.

---

## 4. What Is the Cost?
* **Let's Encrypt + `cert-manager`:** **`$0.00` (Free)**.
* **AWS ACM Public Certs:** **`$0.00` (Free)**.
