# Pipeline Security (Supply Chain, SLSA, OIDC & Hardening)

## Short Summary (TL;DR)
* **What it is:** Protecting CI/CD systems themselves—because CI/CD holds the "keys to the kingdom" (deploy tokens, cloud IAM roles, production registries, and source code).
* **How it works:** Apply **least-privilege permissions**, **OIDC federation**, **SHA-pinned third-party actions**, **SAST/SCA/secret/container scanning**, **ephemeral runners**, **protected branches**, and **artifact signing (Cosign/SLSA)**.
* **Real-world production use:** Preventing poisoned dependency attacks, malicious PR script injection (`pull_request_target` traps!), credential leaks in logs, and unauthorized prod deploys.
* **Cost:** **OSS security tools (`gitleaks`, `trivy`, `semgrep`, `cosign`, `zizmor`) are `$0.00` (Free)**.

---

## 1. Why CI/CD Is a Prime Attack Target
Compromising a build pipeline lets attackers sneak backdoors into *signed, trusted production builds*—as seen in major supply-chain incidents (SolarWinds, Codecov, tj-actions).

---

## 2. How Does It Work? (Hardening Checklist)
1. **GitHub Actions Permissions:** Default `permissions: contents: read` at workflow top; grant `id-token: write` only to the exact deploy job.
2. **Pin Third-Party Actions by Full SHA:** `uses: actions/checkout@<40-char-sha> # v4` (tags can be silently repointed by compromised maintainers!).
3. **Avoid Script Injection:** Never interpolate `${{ github.event.pull_request.title }}` directly inside `run:` shell commands—pass via `env:` instead!
4. **Never Combine `pull_request_target` + Checking Out PR Code** (classic privilege-escalation vulnerability!).
5. **Automated Security Gates:** Run `gitleaks` (secrets), `semgrep` (SAST), `trivy` (SCA + images + IaC), generate **SBOM**, and sign images with **Cosign**.

---

## 3. How It Is Used in Real-World Production Apps
* **Audit Workflows with `zizmor`:** Scan `.github/workflows/*.yml` automatically on every PR to catch CI security misconfigurations immediately.

---

## 4. What Is the Cost?
* **`$0.00` (Free & Open Source)**.
