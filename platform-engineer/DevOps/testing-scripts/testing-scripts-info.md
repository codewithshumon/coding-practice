# Testing Scripts (`shellcheck`, `shfmt`, `bats` & `pytest`)

## Short Summary (TL;DR)
* **What it is:** Automated static linting, formatting, dry-run validation, and unit/integration tests that catch bugs in Bash and Python scripts *before* they touch production.
* **How it works:** Run **`shellcheck`** (static bugs), **`shfmt`** (consistent formatting), **`bash -n`** (syntax check), **`bats`** (Bash Automated Testing System), and **`pytest`** (Python tests) inside CI.
* **Real-world production use:** Testing backup/deploy logic against mock commands/temp dirs on every PR so a typo in a script never wipes data or breaks a release.
* **Cost:** **`$0.00` (Free & Open Source)**.

---

## 1. Why Test Ops Scripts?
A broken deploy or cleanup script often has a wider blast radius than an application bug—yet teams skip testing scripts far too often.

---

## 2. How Does It Work?
1. **Bash Quality Gate:**
   * `bash -n script.sh` (parse syntax without running)
   * `shellcheck script.sh` (flags unquoted vars, bad tests, unused vars)
   * `shfmt -d .` (check formatting)
   * **`bats test/`** (assert exit codes, stdout/stderr, and file side effects)
2. **Python Quality Gate:** `ruff` (lint + format), `mypy` (optional types), and `pytest` with mocked API/AWS calls (`moto`/`responses`).
3. **Design for Testability:** Put logic in functions, inject paths/flags, and guard execution behind `[[ "${BASH_SOURCE[0]}" == "$0" ]]`.

---

## 3. How It Is Used in Real-World Production Apps
* **PR Gate:** Run `shellcheck` + `bats` + `pytest` automatically in GitHub Actions whenever `scripts/**` changes.

---

## 4. What Is the Cost?
* **`$0.00` (Free & Open Source)**.
