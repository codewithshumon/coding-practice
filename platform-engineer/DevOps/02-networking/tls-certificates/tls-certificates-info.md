# TLS Certificates (SSL/HTTPS, CAs, Chains & mTLS)

## Short Summary (TL;DR)
* **What it is:** Cryptographic **X.509 certificates** used by **TLS 1.2/1.3** to prove server (and optionally client) identity, encrypt traffic in transit, and prevent man-in-the-middle tampering.
* **How it works:** Asymmetric crypto (RSA/ECDSA) validates the signed certificate chain against trusted **Certificate Authorities (CAs)** during the TLS handshake, then negotiates fast symmetric session keys.
* **Real-world production use:** Terminating HTTPS on ALBs/CloudFront/NGINX/Ingress with **Let's Encrypt (`cert-manager`)** or **AWS ACM**, automating renewals before expiration, and enforcing **mTLS** between internal services.
* **Cost:** **Let's Encrypt & AWS ACM public certs are `$0.00` (Free)**; commercial EV/OV certs cost ~$50–$500/yr.

---

## 1. What Are TLS Certificates?
A TLS cert binds a domain name (SAN) to a public key signed by a trusted CA—without valid chain + matching hostname + unexpired dates, browsers and APIs reject the connection.

---

## 2. How Does It Work?
1. **Certificate Files:** Private key (`.key`, **never share!**), leaf certificate (`.crt`), intermediate CA chain (`fullchain.pem`).
2. **Validation Types:** **DV** (Domain Validated via HTTP-01 or DNS-01 challenge — standard for automation), OV/EV (org verified).
3. **SNI & TLS Termination:** Server Name Indication (SNI) hosts multiple TLS domains on one IP. **TLS termination** decrypts at the LB/Ingress; **re-encryption** or **mTLS** encrypts east-west traffic inside the mesh/VPC.
4. **Inspect Live Cert:** `echo | openssl s_client -connect example.com:443 -servername example.com 2>/dev/null | openssl x509 -noout -dates -subject`.

---

## 3. How It Is Used in Real-World Production Apps
* **Zero Manual Renewals:** Automate certs via **ACM** (AWS) or **cert-manager** (K8s) and alert if any public endpoint cert expires within 14 days.

---

## 4. What Is the Cost?
* **Let's Encrypt / ACM Public Certs:** **`$0.00` (Free)**.
