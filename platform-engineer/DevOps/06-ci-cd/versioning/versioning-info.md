# Versioning (Semantic Versioning / SemVer, CalVer & Git SHA)

## Short Summary (TL;DR)
* **What it is:** Assigning structured, unambiguous version numbers to software releases, Docker images, Helm charts, and Terraform modules so teams know **what changed and whether upgrades are breaking**.
* **How it works:** **SemVer (`MAJOR.MINOR.PATCH`)** signals compatibility—`MAJOR` (breaking change), `MINOR` (backward-compatible feature), `PATCH` (bug fix); **CalVer (`YYYY.MM.DD`)** fits continuous/date-based apps; **Git SHA** gives exact commit traceability.
* **Real-world production use:** Pinning Terraform modules (`~> 5.0`), Helm charts, npm/Python packages, and API versions—plus automating bumps/changelogs via **Conventional Commits** (`release-please` / `semantic-release`).
* **Cost:** **`$0.00` (Free — standard & OSS tools)**.

---

## 1. SemVer vs CalVer vs Git SHA
* **Libraries / Modules / APIs:** Use **SemVer** (`v2.4.1`) so consumers safely accept patch/minor updates without breakage.
* **SaaS / Internal Microservices:** Deploy every merge with **`sha-<commit>`**, and cut **SemVer** or **CalVer** (`2026.12.28`) release tags for milestones/changelogs.

---

## 2. How Does It Work?
1. **Conventional Commits Mapping:** `fix:` → `PATCH`, `feat:` → `MINOR`, `feat!:` / `BREAKING CHANGE:` → `MAJOR`.
2. **Pre-Release Suffixes:** `v2.0.0-alpha.1`, `v2.0.0-rc.1` for staging/canary validation.
3. **Version Constraints:** `= 1.2.3` (exact pin), `~> 1.2` (Terraform: `>=1.2.0, <2.0.0`).

---

## 3. How It Is Used in Real-World Production Apps
* **Automated Releases:** `release-please` opens a live "Release PR" accumulating changelogs and automatically tags SemVer versions on merge.

---

## 4. What Is the Cost?
* **`$0.00` (Free)**.
