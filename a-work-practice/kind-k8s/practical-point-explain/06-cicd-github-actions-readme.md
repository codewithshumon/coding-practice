# `06-cicd-github-actions-buildkit/README.md` — Line-by-Line & Flag-by-Flag Explanation

Source file: `/home/shumon/Documents/coding-practice/practical/06-cicd-github-actions-buildkit/README.md`

## Short Summary (TL;DR)
* **What this file does:** Walks through setting up **Part A: GitHub Actions CI/CD + BuildKit + Trivy + Argo CD GitOps**: installing **Trivy** (container vulnerability scanner) via its signed APT repository, registering a **GitHub Self-Hosted Runner** on your machine (`./run.sh`), pushing `.github/workflows/polyglot-cicd.yml` to GitHub, and triggering the 3-job pipeline (`lint-and-test` $\rightarrow$ `build-scan-push` $\rightarrow$ `update-gitops`) that builds `sha-<commit>` images, scans them, pushes to `localhost:5001`, updates `values.yaml` with `[skip ci]`, and lets Argo CD auto-deploy to `staging`.
* **Why it is needed:** GitHub's cloud-hosted runners cannot reach your private `localhost:5001` registry, and production CI/CD must scan images for CVEs (`Trivy`), use immutable commit-SHA tags (`sha-<commit>`), and update GitOps (`values.yaml`) instead of running `kubectl apply` directly.
* **Real-world production example:** Enterprise teams run private self-hosted GitHub Actions runners inside their AWS/Azure/GCP VPC so CI can push to private ECR/ACR/GAR registries, scan with Trivy, and open/push GitOps commits (`[skip ci]`) for Argo CD to roll out.

---

## Step 1: Install Trivy (Container Security Scanner) (`lines 9–16`)

```bash
sudo apt-get update && sudo apt-get install -y wget apt-transport-https gnupg
wget -qO - https://aquasecurity.github.io/trivy-repo/deb/public.key | gpg --dearmor | sudo tee /usr/share/keyrings/trivy.gpg > /dev/null
echo "deb [signed-by=/usr/share/keyrings/trivy.gpg] https://aquasecurity.github.io/trivy-repo/deb generic main" | sudo tee /etc/apt/sources.list.d/trivy.list
sudo apt-get update && sudo apt-get install -y trivy
trivy --version
```

### Line 11: `sudo apt-get update && sudo apt-get install -y wget apt-transport-https gnupg`
* **What it does:** Refreshes APT package lists and installs `wget` (downloader), `apt-transport-https` (HTTPS APT repos), and `gnupg` (GPG key verification). `-y` auto-confirms prompts.
* **Why it is needed:** Ensures your OS can securely download and verify Trivy's GPG-signed repository.
* **Real-world production example:** Standard prerequisite block in Packer/Ansible/Dockerfiles before adding third-party Debian/Ubuntu repositories.

### Line 12: `wget -qO - ...public.key | gpg --dearmor | sudo tee /usr/share/keyrings/trivy.gpg > /dev/null`
* **What it does:**
  * `wget -qO -`: Quietly (`-q`) downloads the public key and prints it to stdout (`-O -`).
  * `gpg --dearmor`: Converts the ASCII-armored key into binary `.gpg` format that modern APT expects.
  * `sudo tee /usr/share/keyrings/trivy.gpg > /dev/null`: Saves it as root into `/usr/share/keyrings/` without flooding the terminal.
* **Why it is needed:** Modern Debian/Kali/Ubuntu replaced deprecated `apt-key` with per-repo keyrings (`signed-by=...`) so one third-party key cannot sign packages for other repos.
* **Real-world production example:** Supply-chain security best practice on production Linux build agents.

### Line 13: `echo "deb [signed-by=/usr/share/keyrings/trivy.gpg] ..." | sudo tee /etc/apt/sources.list.d/trivy.list`
* **What it does:** Adds Trivy's official APT repository to `/etc/apt/sources.list.d/trivy.list`, explicitly pinned to `trivy.gpg`.
* **Why it is needed:** `trivy` is not in default Debian/Kali APT repos; this tells `apt` where to fetch it.
* **Real-world production example:** Keeps `trivy` automatically updated alongside regular OS security patches.

### Lines 14–15: `sudo apt-get update && sudo apt-get install -y trivy` & `trivy --version`
* **What it does:** Refreshes APT to read the new `trivy.list`, installs `trivy`, and verifies the installation (`trivy --version`).
* **Why it is needed:** Your GitHub Actions self-hosted runner executes `trivy image ...` during the `build-scan-push` job.
* **Real-world production example:** CI fails the build if Trivy finds `CRITICAL` or `HIGH` CVEs before an image ever reaches production.

---

## Step 2: Register a GitHub Self-Hosted Runner (`lines 20–29`)

* **What it does:** Downloads and registers the GitHub Actions Runner agent on your local machine (`~/actions-runner`) and starts it with `./run.sh`.
* **Why it is needed:** GitHub's free cloud runners live on Microsoft/GitHub servers and **cannot** reach `localhost:5001` on your laptop. A self-hosted runner executes the workflow jobs directly on your machine with access to Docker, BuildKit, Trivy, and `localhost:5001`.
* **Real-world production example:** Companies run ephemeral self-hosted runners (using Actions Runner Controller / ARC on Kubernetes) inside private VPCs so CI can push to private ECR/Artifactory registries without exposing them to the internet.

---

## Step 3: Push the Workflow File to GitHub (`lines 33–39`)

```bash
cd /home/shumon/Documents/coding-practice
git add .github/workflows/polyglot-cicd.yml practical/
git commit -m "feat: add GitHub Actions + BuildKit + Trivy + GitOps pipeline"
git push origin HEAD
```

* **What it does:** Commits and pushes `.github/workflows/polyglot-cicd.yml` (where GitHub looks for CI workflows) and `practical/` to GitHub.
* **Why it is needed:** GitHub Actions only recognizes workflow files committed to `.github/workflows/` on GitHub.
* **Real-world production example:** All CI pipelines live as code ("Pipeline as Code") in `.github/workflows/` so changes go through PR review.

---

## Step 4: Trigger & Watch the Full End-to-End Pipeline (`lines 43–49`)

* **What it does:** Manually triggers **Polyglot CI/CD (BuildKit + Trivy + GitOps)** from the GitHub Actions UI (**Run workflow**), running 3 sequential jobs on your runner:
  1. **`lint-and-test`** — Validates code/Helm chart (`helm lint`).
  2. **`build-scan-push`** — Uses BuildKit to build images tagged with **`sha-<commit>`**, scans them with **Trivy**, and pushes to `localhost:5001`.
  3. **`update-gitops`** — Updates `values.yaml` with the new `sha-...` tag and pushes a commit with **`[skip ci]`** in the commit message.
  4. **Argo CD** — Detects the new `values.yaml` commit and automatically rolls out the `sha-...` image to `staging`.
* **Why it is needed:**
  * **`sha-<commit>` tags:** Immutable tags (unlike `:latest`) guarantee exact traceability from running Pod $\rightarrow$ Git commit.
  * **`[skip ci]`:** Prevents an infinite CI loop! Without `[skip ci]`, `update-gitops` pushing to Git would trigger the CI workflow all over again forever.
* **Real-world production example:** Full enterprise GitOps loop separating **CI** (GitHub Actions builds, scans, pushes image, bumps tag in Git) from **CD** (Argo CD pulls Git and updates Kubernetes).
