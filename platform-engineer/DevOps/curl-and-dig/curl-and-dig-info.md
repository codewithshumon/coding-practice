# `curl` and `dig` (HTTP/TLS & DNS Debugging CLIs)

## Short Summary (TL;DR)
* **What it is:** The two indispensable CLI tools for inspecting **Layer 7 HTTP/TLS APIs (`curl`)** and **DNS resolution (`dig`)** directly from any terminal, CI runner, or debug container.
* **How it works:** **`curl`** sends crafted HTTP requests (methods, headers, JSON, certs) and prints status/timing/TLS handshakes; **`dig`** queries specific DNS servers for exact record types, TTLs, and delegation traces.
* **Real-world production use:** Testing health endpoints, verifying CDN cache headers (`CF-Cache-Status`/`X-Cache`), debugging DNS propagation delays, and measuring DNS/TCP/TLS/TTFB breakdown timings.
* **Cost:** **`$0.00` (Free & Open Source)**.

---

## 1. What Are `curl` and `dig`?
Browsers hide headers, redirect chains, and DNS details—`curl` and `dig` show you the exact truth on the wire.

---

## 2. How Does It Work?
1. **Essential `curl` Commands:**
   * `curl -sS -o /dev/null -w "code=%{http_code} dns=%{time_namelookup} tcp=%{time_connect} tls=%{time_appconnect} ttfb=%{time_starttransfer}\n" https://example.com`
   * `curl -vkI https://api.example.com` (headers + verbose TLS handshake)
   * `curl -X POST -H "Content-Type: application/json" -d '{"ok":true}' https://api.example.com/hook`
   * `curl --resolve app.example.com:443:127.0.0.1 https://app.example.com` (test before DNS cutover!)
2. **Essential `dig` Commands:**
   * `dig +short api.example.com A`
   * `dig @8.8.8.8 api.example.com` (bypass local cache)
   * `dig +trace example.com` (full Root → TLD → Auth walk)

---

## 3. How It Is Used in Real-World Production Apps
* **Smoke Tests in CI/CD:** Run `curl --fail --retry 5` after deploys to verify HTTP 200 readiness before closing the pipeline.

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
