# CI/CD Build Stages (Compile, Package, Scan & Publish)

## Short Summary (TL;DR)
* **What it is:** The logical phases inside a CI pipeline that turn raw source code into verified, runnable, versioned artifacts ready for deployment.
* **How it works:** Stages execute sequentially (`lint → test → build → scan → publish → deploy`) while jobs *within* the same stage run in parallel to minimize wall-clock time.
* **Real-world production use:** Compiling Go/TS/Java binaries, building multi-stage OCI images via BuildKit, passing SBOM/Trivy gates, and pushing immutable SHA-tagged images to ECR/GHCR.
* **Cost:** **`$0.00` (Concept)**; consumes CI runner minutes/compute.

---

## 1. Why Split Pipelines into Stages?
Grouping related checks into clear stages provides fast failure signals, cleaner logs, explicit artifact handoffs, and safe security boundaries (e.g., never push an image that failed tests or scans!).

---

## 2. How Does It Work?
1. **Typical Stage DAG:**
   * **Validate:** `lint`, `fmt`, `secret-scan` (parallel)
   * **Test:** `unit-tests`, `integration-tests` (parallel)
   * **Build & Package:** compile binary / `docker buildx` (cache enabled)
   * **Security Gate:** `trivy`, `syft` SBOM, sign with `cosign`
   * **Publish & Deploy:** push to registry → update staging/prod
2. **Matrix Builds:** Test across multiple language versions or build multi-arch (`linux/amd64` + `linux/arm64` Graviton) images concurrently.

---

## 3. How It Is Used in Real-World Production Apps
* **Arm64 + x86 Multi-Arch:** Publish unified manifest lists in the build stage so local Apple Silicon Macs and AWS Graviton prod nodes pull native images seamlessly.

---

## 4. What Is the Cost?
* **Depends on CI runner minutes.**
