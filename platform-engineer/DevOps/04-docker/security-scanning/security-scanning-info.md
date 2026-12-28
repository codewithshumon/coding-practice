# Container Security Scanning (Trivy, Grype, SBOM & Signing)

## Short Summary (TL;DR)
* **What it is:** Automated scanning of container images, OS packages, language dependencies, secrets, and Dockerfiles for **known CVEs and misconfigurations** before deployment.
* **How it works:** Tools like **Trivy** or **Grype** match your image's installed package inventory (**SBOM** via Syft) against live vulnerability databases (NVD, OS advisories) and fail CI on `HIGH`/`CRITICAL` fixable CVEs.
* **Real-world production use:** Running Trivy in GitHub Actions/GitLab CI + ECR Enhanced Scanning, generating CycloneDX/SPDX SBOMs, and signing images with **Cosign (Sigstore)**.
* **Cost:** **Trivy, Grype, Syft, and Cosign are `$0.00` (Free & Open Source)**.

---

## 1. What Is Container Security Scanning?
Base images inherit hundreds of OS libraries that gain newly discovered CVEs every week—automated scanning catches vulnerable images before they ever reach production.

---

## 2. How Does It Work?
1. **Trivy One-Liner:** `trivy image --severity HIGH,CRITICAL --ignore-unfixed --exit-code 1 myapp:sha-1234` (also scans IaC: `trivy config .`, repos/secrets: `trivy fs .`).
2. **Shift-Left + Continuous:** Scan at **build time** (PR gate), **registry level** (catches new CVEs in already-pushed images), and **runtime** (admission policies).
3. **Supply Chain Hygiene:** Emit SBOMs (`syft myapp:tag -o cyclonedx-json`) and sign images with **Cosign** verified by Kyverno/OPA in K8s.

---

## 3. How It Is Used in Real-World Production Apps
* **Noise Control:** Start CI blocking on `CRITICAL` with `--ignore-unfixed` first, rebuild base images weekly via Renovate, then tighten to `HIGH`.

---

## 4. What Is the Cost?
* **Trivy / Grype / Syft / Cosign:** **`$0.00` (Free)**.
