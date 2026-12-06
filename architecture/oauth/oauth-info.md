# OAuth 2.0 & OpenID Connect (OIDC)

## Short Summary (TL;DR)
* **What they are:** Open security standards—**OAuth 2.0** handles **delegated authorization** (*"let App X access my Google Drive/GitHub"*), and **OpenID Connect (OIDC)** sits on top of OAuth 2.0 to provide **authentication / SSO** (*"Sign in with Google / GitHub / Okta"* + JWT `id_token`).
* **How they work:** Web/mobile apps use **Authorization Code Flow + PKCE** (exchanging a one-time `code` on the backend for an `access_token` + `id_token`); service-to-service & CI/CD use **Client Credentials** or **OIDC Workload Identity Federation**.
* **Real-world production use:** Powers "Login with Google/GitHub", enterprise SSO into **Argo CD / Grafana / AWS / Azure / GCP**, and **passwordless CI/CD** (GitHub Actions OIDC $\rightarrow$ AWS IAM / GCP / Azure).
* **Cost:** **Protocols are `$0.00` (Open Standards)**; self-hosted **Keycloak** is `$0` free, while managed IdPs (**Auth0, Cognito, Clerk, Okta**) have generous free tiers (10,000–50,000 MAUs free).

---

## 1. OAuth 2.0 vs. OIDC
* **OAuth 2.0 (Authorization):** Issues `access_token`s with scoped permissions (`read:repos`, `email`).
* **OIDC (Authentication):** Adds an `id_token` (signed JWT with `sub`, `email`, `name`) + `/userinfo` + `/.well-known/openid-configuration` discovery.

---

## 2. How Does It Work?
1. **Authorization Code + PKCE (Modern Web/Mobile):** Browser redirects to IdP $\rightarrow$ user logs in $\rightarrow$ IdP returns short-lived `code` $\rightarrow$ backend exchanges `code + code_verifier` for tokens securely.
2. **OIDC Federation (DevOps Superpower):** GitHub Actions / Kubernetes Pods present a signed OIDC JWT to AWS STS / Azure / GCP and receive temporary cloud credentials—eliminating static API keys!

---

## 3. How It Is Used in Real-World Production Apps
* **Internal Tool SSO:** Argo CD, Grafana, and Jenkins authenticate engineers via Google Workspace / Okta / GitHub OIDC instead of local admin passwords.

---

## 4. What Is the Cost?
* **Keycloak (Self-Hosted):** `$0` license.
* **AWS Cognito:** **50,000 MAUs/month FREE**; **Auth0 / Clerk:** 7,500–10,000+ MAUs free.
