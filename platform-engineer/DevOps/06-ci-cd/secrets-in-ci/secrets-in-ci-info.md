# Secrets in CI/CD (OIDC Federation, Masking & Zero Static Keys)

## Short Summary (TL;DR)
* **What it is:** Securely authenticating CI/CD pipelines to cloud providers, registries, and APIs **without hardcoding credentials in repos or relying on long-lived static keys**.
* **How it works:** **Best practice is OIDC (OpenID Connect) federation**—CI exchanges a short-lived signed JWT for temporary AWS/GCP/Azure STS credentials (15–60 min). Remaining tokens use encrypted CI secret stores with auto-masking.
* **Real-world production use:** Eliminating static `AWS_ACCESS_KEY_ID`/`SECRET_ACCESS_KEY` from GitHub Secrets, restricting prod secrets to **protected branches/environments**, and scanning every commit with `gitleaks`.
* **Cost:** **`$0.00` (Free — built into GitHub Actions, GitLab CI, AWS IAM OIDC)**.

---

## 1. Why Static CI Keys Are Risky
A single leaked static `AWS_SECRET_ACCESS_KEY` stays valid forever until rotated manually, works from anywhere on earth, and gets copied across dozens of repos.

---

## 2. How Does It Work?
1. **OIDC Federation (Gold Standard):** Configure AWS IAM Identity Provider trusting `token.actions.githubusercontent.com`, scoped strictly to `repo:org/app:ref:refs/heads/main` (never `*`!).
2. **Environment Scoping:** Put production secrets inside protected **Environments** requiring reviewer approval—never expose prod secrets to fork PRs!
3. **Leak Prevention:** Never `echo` secrets or enable `set -x` around tokens; run `gitleaks` in pre-commit & CI; rotate any leaked secret **immediately** (git history scrub alone isn't enough!).

---

## 3. How It Is Used in Real-World Production Apps
* **Zero Long-Lived Keys:** GitHub Actions assumes an AWS IAM Role via OIDC (`aws-actions/configure-aws-credentials`) valid only for the duration of that single workflow job.

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
