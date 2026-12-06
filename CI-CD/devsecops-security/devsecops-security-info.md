# DevSecOps Security (Trivy, SAST, SBOM & Cosign)

## Short Summary (TL;DR)
* **What it is:** Automated **supply-chain security scanning and image signing** built directly into CI/CD pipelines—using **Trivy** (CVE + IaC + secret scanning), **SAST** (Semgrep/SonarQube), **SBOMs** (Software Bill of Materials), and **Sigstore Cosign** (cryptographic image signing).
* **How it works:** CI scans source code (`gitleaks`, `semgrep`), scans Terraform/Helm (`trivy config` / `checkov`), scans the built container image (`trivy image --severity CRITICAL,HIGH --exit-code 1`), generates an SBOM, and signs the image digest with **Cosign** before Kubernetes admission controllers (**Kyverno**) allow it to run.
* **Real-world production use:** Stops leaked API keys, vulnerable OS packages (like Log4j/OpenSSL CVEs), and unsigned/tampered images from ever reaching `prod` EKS/GKE clusters.
* **Cost:** **Trivy, Gitleaks, Syft, Cosign, and Kyverno are `$0.00` (100% Free & Open Source)**; enterprise SaaS dashboards (Snyk, Wiz, Prisma Cloud) are paid per developer/workload.

---

## 1. What Is DevSecOps in CI/CD?
**DevSecOps** ("Shift-Left Security") automates security checks inside every PR and build instead of waiting for a manual security audit before launch.

---

## 2. How Does It Work?
1. **Pre-Commit / PR:** `gitleaks` blocks accidentally committed AWS keys; `semgrep` catches SQLi/XSS in code; `trivy config` flags `runAsRoot` or `0.0.0.0/0` in Terraform/K8s YAML.
2. **Post-Build Image Scan:** `trivy image` scans OS + language dependencies (`package-lock.json`, `requirements.txt`, `go.mod`).
3. **Sign & Verify (Cosign + Kyverno):** CI signs `sha-<commit>` with Cosign; Kyverno in Kubernetes rejects any Pod whose image signature isn't verified!

---

## 3. How It Is Used in Real-World Production Apps
* **Zero-Trust Supply Chain:** `build-scan-push` fails the pipeline on `CRITICAL` CVEs with available fixes (`--ignore-unfixed`), protecting production without blocking builds on unpatchable noise.

---

## 4. What Is the Cost?
* **Open-Source Stack (Trivy, Semgrep OSS, Gitleaks, Cosign, Kyverno):** **`$0.00` (Free)**.
* **Commercial Platforms (Snyk, Wiz, SonarCloud):** Free tiers for small/open-source repos; paid plans `$25–$100+/dev/mo`.
