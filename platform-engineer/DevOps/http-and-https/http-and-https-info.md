# HTTP & HTTPS (Methods, Status Codes, Headers & Versions)

## Short Summary (TL;DR)
* **What it is:** The Layer 7 request/response protocol powering the web, REST APIs, webhooks, and microservices (**HTTPS** wraps HTTP inside encrypted **TLS**).
* **How it works:** Clients send a **method** (`GET`, `POST`, `PUT`, `PATCH`, `DELETE`), URL path, **headers** (`Host`, `Authorization`, `Content-Type`), and optional body; servers reply with a **status code**, headers, and body.
* **Real-world production use:** Configuring reverse proxies, health checks, CORS, caching (`Cache-Control`, `ETag`), diagnosing `4xx`/`5xx` incidents, and migrating to **HTTP/2** (multiplexing) or **HTTP/3** (QUIC over UDP).
* **Cost:** **`$0.00` (Free — open standards)**.

---

## 1. What Are HTTP and HTTPS?
Understanding HTTP semantics makes API debugging, CDN caching, load-balancer routing, and latency optimization straightforward.

---

## 2. How Does It Work?
1. **Status Code Families:** `2xx` (OK/Created), `3xx` (Redirects — `301` permanent, `302/307` temp, `304` cached), `4xx` (Client error — `400`, `401` unauth, `403` forbidden, `404`, `429` rate limit), `5xx` (Server error — `500`, `502` bad gateway, `503` unavailable, `504` gateway timeout).
2. **Protocol Evolution:** HTTP/1.1 (keep-alive, head-of-line blocking) → HTTP/2 (binary, single TCP multiplexed streams, header compression) → HTTP/3 (QUIC/UDP, faster handshake & loss recovery).
3. **Key Headers:** `Host`, `X-Forwarded-For`, `X-Forwarded-Proto`, `Authorization`, `Cache-Control`, `Retry-After`.

---

## 3. How It Is Used in Real-World Production Apps
* **Fast 502/504 Triage:** `502` usually means proxy couldn't reach/parse upstream (app crashed or wrong port); `504` means upstream took longer than proxy read timeout.

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
