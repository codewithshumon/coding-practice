# JWT (JSON Web Tokens)

## Short Summary (TL;DR)
* **What it is:** A compact, self-contained, cryptographically signed **token format (RFC 7519)** used for stateless authentication and authorization between clients, APIs, and microservices (including Kubernetes & OIDC!).
* **How it works:** Consists of `Header.Payload.Signature` (Base64URL-encoded); the Auth server signs it with a **Secret (`HS256`)** or **Private Key (`RS256`/`EdDSA`)**, and any backend API verifies the signature + `exp` (expiry) locally without hitting a database on every request.
* **Real-world production use:** Short-lived **Access Tokens (15 min)** + HTTP-only **Refresh Tokens (7–30 days)** for web/mobile apps, plus **OIDC ID Tokens** powering GitHub Actions $\rightarrow$ AWS/Azure/GCP passwordless auth and Kubernetes ServiceAccount tokens!
* **Cost:** **`$0.00` (Open Standard)**—built into every language (`jsonwebtoken`, `jose`, `PyJWT`, `golang-jwt`).

---

## 1. What Is a JWT?
A **JWT** lets a service trust claims (`sub`: user ID, `role`: admin, `exp`: expiration) without calling the Auth database on every API request. *(Remember: JWTs are **signed**, NOT encrypted—anyone can Base64-decode the payload, so never put passwords or PII secrets inside a JWT!)*

---

## 2. How Does It Work?
1. **Structure:** `Header` (algorithm `RS256`/`HS256`) **.** `Payload` (`sub`, `iss`, `aud`, `exp`, `iat`) **.** `Signature`.
2. **`RS256` (Asymmetric) vs `HS256` (Symmetric):** In microservices, prefer **`RS256`**—only the Auth service holds the Private Key to sign tokens, while `node-api`, `python-api`, and `go-api` verify using the public **JWKS** endpoint (`/.well-known/jwks.json`).
3. **Revocation:** Keep Access Tokens short-lived (`5–15 min`) and store Refresh Tokens (or revoked `jti` IDs) in **Redis** so logout/compromise invalidation works immediately.

---

## 3. How It Is Used in Real-World Production Apps
* **Storage Security:** Store tokens in **`HttpOnly; Secure; SameSite=Lax` cookies** (not `localStorage`, which is vulnerable to XSS theft!).

---

## 4. What Is the Cost?
* **JWT Standard & Libraries:** **`$0.00` (Free)**.
