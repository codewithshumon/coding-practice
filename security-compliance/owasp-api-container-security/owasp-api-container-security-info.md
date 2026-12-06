# OWASP Top 10, API & Container Hardening Security

## Short Summary (TL;DR)
* **What it is:** Practical application, API, and container security defense covering **OWASP Top 10 / API Security Top 10** (BOLA/IDOR, Injection, SSRF, Broken Auth) plus **Linux Container Hardening** (`non-root`, `readOnlyRootFilesystem`, `drop: ["ALL"]`, `seccomp`, `no-new-privileges`).
* **How it works:** Combines defense-in-depth at **Edge** (WAF + TLS + Rate Limiting), **App** (Parameterized SQL/ORMs, Zod/DTO validation, JWT `RS256` + `HttpOnly` cookies, SSRF protection), **Host/IMDS** (`IMDSv2` required!), and **Container/K8s** (`PodSecurity: restricted` + Kyverno + Trivy).
* **Real-world production use:** Prevents the most common real-world breaches—SSRF stealing EC2/ECS IAM credentials (`IMDSv1`), IDOR leaking another tenant's invoices, and container escapes via privileged/root Pods.
* **Cost:** **`$0.00` for secure architecture, `PodSecurity`, `IMDSv2`, and Trivy/Semgrep OSS**; prevents catastrophic breach/ransomware costs.

---

## 1. Top DevOps & App Security Risks & Fixes
1. **SSRF $\rightarrow$ Cloud Credential Theft:** An SSRF bug lets an attacker make your server fetch `http://169.254.169.254/latest/meta-data/iam/security-credentials/` and steal your AWS IAM Role! **Fix:** Enforce **IMDSv2** (`http_tokens = "required"`) + egress filtering.
2. **Container Escape / Privilege Escalation:** **Fix:** Numeric non-root `USER 10001`, `readOnlyRootFilesystem: true`, `allowPrivilegeEscalation: false`, `capabilities.drop: ["ALL"]`, `seccompProfile: RuntimeDefault`, and `automountServiceAccountToken: false`.
3. **BOLA / IDOR (API1:2023):** Every query must scope by authenticated `user_id` / `tenant_id` (enforced by PostgreSQL RLS + NestJS/FastAPI guards).
4. **Supply Chain:** Pinned base image digests, Trivy CVE gates, and Cosign signatures.
