# Linting & Static Analysis in CI/CD (Code, Docker, YAML, IaC & Secrets)

## Short Summary (TL;DR)
* **What it is:** Fast automated checks that catch syntax errors, style drift, anti-patterns, unused variables, and security flaws *without executing the app*.
* **How it works:** Run specialized linters in parallel early in CI (and locally via **`pre-commit`** hooks) so bikeshedding and obvious bugs fail in seconds.
* **Real-world production use:** Enforcing clean, uniform code and infrastructure across teams—covering Python, JS/TS, Go, Shell, Dockerfiles, Kubernetes YAML, and Terraform.
* **Cost:** **`$0.00` (Free & Open Source)**.

---

## 1. Essential DevOps Linters Cheat Sheet
Stop wasting human code-review time on formatting, missing quotes, or forgotten `terraform fmt`!

---

## 2. How Does It Work?
1. **Application Code:** `ruff` (Python), `eslint` + `prettier` (JS/TS), `golangci-lint` (Go).
2. **Infra & DevOps:**
   * **Bash:** `shellcheck` + `shfmt`
   * **Dockerfile:** `hadolint`
   * **YAML / K8s:** `yamllint` + `kubeconform` + `helm lint`
   * **Terraform:** `terraform fmt -check` + `terraform validate` + `tflint` + `trivy config`
   * **Secrets:** `gitleaks` / `trufflehog` (blocks leaked keys!)
3. **Shift Left:** Install **`pre-commit`** so developers catch issues before even pushing commits.

---

## 3. How It Is Used in Real-World Production Apps
* **Fail Fast Stage 1:** Linting finishes in <30 seconds and saves expensive build/deploy minutes on broken PRs.

---

## 4. What Is the Cost?
* **`$0.00` (Free & Open Source)**.
